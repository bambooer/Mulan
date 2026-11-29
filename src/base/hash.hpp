// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 Zhang Guolong

// owns:      deterministic string hashing
// not:       containers (callers pick the container) or interning (base/string_interner.hpp)
// pass:      cross-cutting
// concept:   hashing

#pragma once

#include <cstdint>
#include <string_view>

namespace muc {

// FNV-1a 64. std::hash<std::string_view> is implementation-defined and may differ between
// toolchains, while interner IDs and cache keys must be reproducible across builds.
inline constexpr std::uint64_t kFnvOffset64 = 1469598103934665603ull;
inline constexpr std::uint64_t kFnvPrime64 = 1099511628211ull;

constexpr std::uint64_t fnv1a64(std::string_view text) noexcept {
  std::uint64_t hash = kFnvOffset64;
  for (unsigned char byte : text) {
    hash ^= byte;
    hash *= kFnvPrime64;
  }
  return hash;
}

}  // namespace muc
