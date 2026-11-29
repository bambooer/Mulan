// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 Zhang Guolong

// owns:      StringInterner implementation
// not:       see base/string_interner.hpp
// pass:      syntax onwards
// concept:   interning

#include "base/string_interner.hpp"

#include <cassert>

namespace muc {

InternedString StringInterner::intern(std::string_view text) {
  const auto found = index_.find(text);
  if (found != index_.end()) return InternedString{found->second};

  const auto id = static_cast<std::uint32_t>(text_.size());
  text_.emplace_back(text);
  // The map key is a view into the deque element, which is stable from here on.
  index_.emplace(std::string_view(text_.back()), id);
  return InternedString{id};
}

std::string_view StringInterner::view(InternedString id) const {
  assert(id.valid() && id.value() < text_.size());
  return text_[id.value()];
}

}  // namespace muc
