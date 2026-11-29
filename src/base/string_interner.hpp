// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 Zhang Guolong

// owns:      deduplicated text with stable IDs and stable views
// not:       source text (source/source_manager.hpp) or symbol semantics
// pass:      syntax onwards
// concept:   interning

#pragma once

#include <cstddef>
#include <cstdint>
#include <deque>
#include <string>
#include <string_view>
#include <unordered_map>

#include "base/id.hpp"

namespace muc {

class StringInterner {
 public:
  // IDs are assigned in first-intern order and never reused.
  InternedString intern(std::string_view text);

  // INVARIANT: `id` must be valid and was minted by this interner.
  [[nodiscard]] std::string_view view(InternedString id) const;

  [[nodiscard]] std::size_t size() const noexcept { return text_.size(); }

 private:
  // WHY deque: its elements are never relocated, so string_views handed out by view() stay
  // valid as the interner grows. A vector would invalidate every view on reallocation.
  std::deque<std::string> text_;
  std::unordered_map<std::string_view, std::uint32_t> index_;
};

}  // namespace muc
