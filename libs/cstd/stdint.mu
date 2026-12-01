// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 Zhang Guolong

public unit;

// cstd.stdint — ISO C <stdint.h> fixed-width type aliases (L1).
// The compiler primitives are char (signed 8-bit) and byte (unsigned 8-bit).

public type int8_t = char;
public type uint8_t = byte;
public type int16_t = short;
public type uint16_t = ushort;
public type int32_t = int;
public type uint32_t = uint;
public type int64_t = long;
public type uint64_t = ulong;

public type intptr_t = isize;
public type uintptr_t = usize;
public type intmax_t = long;
public type uintmax_t = ulong;
