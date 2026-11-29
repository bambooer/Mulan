// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 Zhang Guolong

// owns:      a half-open byte range inside one source file
// not:       line/column resolution (source/source_manager.hpp) or the source text
// pass:      source onwards
// concept:   source location

#pragma once

#include <compare>
#include <cstdint>

#include "base/id.hpp"

namespace muc {

struct Span {
  FileId file;
  std::uint32_t begin = 0;  // byte offset, inclusive
  std::uint32_t end = 0;    // byte offset, exclusive

  [[nodiscard]] static constexpr Span invalid() noexcept { return {}; }
  [[nodiscard]] constexpr bool valid() const noexcept { return file.valid() && begin <= end; }
  [[nodiscard]] constexpr std::uint32_t length() const noexcept { return end - begin; }

  friend constexpr bool operator==(Span lhs, Span rhs) noexcept = default;
  friend constexpr std::strong_ordering operator<=>(Span lhs, Span rhs) noexcept {
    if (auto cmp = lhs.file <=> rhs.file; cmp != 0) return cmp;
    if (auto cmp = lhs.begin <=> rhs.begin; cmp != 0) return cmp;
    return lhs.end <=> rhs.end;
  }
};

}  // namespace muc
