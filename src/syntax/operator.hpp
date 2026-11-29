// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 Zhang Guolong

// owns:      the language's unary/binary operator sets
// not:       precedence or parsing (syntax/parse) or typing (sema/HIR)
// pass:      syntax onwards
// concept:   operator

#pragma once

#include <cstdint>

namespace muc {

enum class UnaryOp : std::uint8_t {
  Negate,
  Positive,
  BitNot,
  LogicalNot,
  AddressOf,
  Deref,
  Move,
};

enum class BinaryOp : std::uint8_t {
  LogicalOr,
  LogicalAnd,
  BitOr,
  BitXor,
  BitAnd,
  ShiftLeft,
  ShiftRight,
  Add,
  Subtract,
  Multiply,
  Divide,
  Remainder,
  Less,
  LessEqual,
  Greater,
  GreaterEqual,
  Equal,
  NotEqual,
};

}  // namespace muc
