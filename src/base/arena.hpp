// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 Zhang Guolong

// owns:      stable-address object storage with dense, deterministic slot indices
// not:       typed IDs (base/id.hpp) or per-object destruction before the arena dies
// pass:      cross-cutting
// concept:   storage

#pragma once

#include <cstddef>
#include <memory>
#include <utility>
#include <vector>

namespace muc {

// WHY a vector of unique_ptr rather than a bump arena: compiler passes hold references to
// arena objects while later passes append. A bump arena would invalidate on growth only if
// blocks moved (they do not), but unique_ptr storage also keeps destruction deterministic and
// needs no alignment math. Allocation cost is not on the hot path of a compiler pass.
template <class T>
class Arena {
 public:
  template <class... Args>
  std::size_t add(Args&&... args) {
    items_.push_back(std::make_unique<T>(std::forward<Args>(args)...));
    return items_.size() - 1;
  }

  T& operator[](std::size_t index) { return *items_[index]; }
  const T& operator[](std::size_t index) const { return *items_[index]; }

  [[nodiscard]] std::size_t size() const noexcept { return items_.size(); }
  [[nodiscard]] bool empty() const noexcept { return items_.empty(); }

  // Deterministic iteration in insertion order.
  template <class Fn>
  void for_each(Fn&& fn) const {
    for (const auto& item : items_) fn(*item);
  }

 private:
  std::vector<std::unique_ptr<T>> items_;
};

}  // namespace muc
