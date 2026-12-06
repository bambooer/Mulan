// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 Zhang Guolong

// owns:      C-style integer promotion, conversion and wrapping rules
// not:       type lookup, diagnostics, or evaluator state
// pass:      base onwards
// concept:   constant integer semantics

#pragma once

#include <cstdint>
#include <limits>

namespace muc {
namespace int_ops {

// Smallest/largest value representable in a signed integer of `bits` width.
[[nodiscard]] inline std::int64_t min_value(int bits) {
  return bits >= 64 ? std::numeric_limits<std::int64_t>::min()
                    : -static_cast<std::int64_t>(std::uint64_t{1} << (bits - 1));
}

[[nodiscard]] inline std::int64_t max_value(int bits) {
  return bits >= 64 ? std::numeric_limits<std::int64_t>::max()
                    : static_cast<std::int64_t>((std::uint64_t{1} << (bits - 1)) - 1);
}

// S04.5.R01.1: usual arithmetic conversions pick the unsigned type when its rank
// reaches the signed one; a wider signed type can represent every unsigned value.
[[nodiscard]] inline bool common_unsigned(bool lhs_unsigned, int lhs_bits,
                                          bool rhs_unsigned, int rhs_bits) {
  if (lhs_unsigned == rhs_unsigned) return lhs_unsigned;
  const int unsigned_bits = lhs_unsigned ? lhs_bits : rhs_bits;
  const int signed_bits = lhs_unsigned ? rhs_bits : lhs_bits;
  return unsigned_bits >= signed_bits;
}

// The low `bits` bits of a two's-complement value, as an unsigned integer.
[[nodiscard]] inline std::uint64_t as_unsigned_bits(std::int64_t value, int bits) {
  const std::uint64_t raw = static_cast<std::uint64_t>(value);
  return bits >= 64 ? raw : raw & ((std::uint64_t{1} << bits) - 1);
}

// Truncate to `bits` and sign-extend signed values, so one stored value always
// represents the declared type's mathematical value (unsigned 64-bit keeps its
// bit pattern).
[[nodiscard]] inline std::int64_t wrap_integer(std::int64_t value, int bits,
                                               bool is_unsigned) {
  if (bits >= 64) return value;
  const std::uint64_t mask = (std::uint64_t{1} << bits) - 1;
  const std::uint64_t raw = static_cast<std::uint64_t>(value) & mask;
  if (is_unsigned) return static_cast<std::int64_t>(raw);
  const std::uint64_t sign = std::uint64_t{1} << (bits - 1);
  if ((raw & sign) != 0) return static_cast<std::int64_t>(raw | ~mask);
  return static_cast<std::int64_t>(raw);
}

struct Promoted {
  std::int64_t value;
  int bits;
  bool is_unsigned;
};

// S04.5.R01.1: byte/char/short/ushort operands are promoted to `int` before use.
[[nodiscard]] inline Promoted promote(std::int64_t value, int bits, bool is_unsigned) {
  if (bits >= 32) return {value, bits, is_unsigned};
  return {value, 32, false};
}

[[nodiscard]] inline bool fits_signed(std::int64_t value, int bits) {
  return value >= min_value(bits) && value <= max_value(bits);
}

}  // namespace int_ops
}  // namespace muc
