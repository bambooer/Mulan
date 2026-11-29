// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 Zhang Guolong

// owns:      strongly typed arena indices (`Id<Tag>`) and the compiler-wide ID aliases
// not:       storage; arenas own the objects an Id points at
// pass:      cross-cutting
// concept:   identity

#pragma once

#include <compare>
#include <cstdint>
#include <functional>
#include <limits>

namespace muc {

// An Id either names one live slot of the arena that minted it, or is invalid.
// Ids are dense indices, never pointer values: they survive vector reallocation and
// serialize deterministically, which is what caches and golden dumps key on.
template <class Tag, class Rep = std::uint32_t>
class Id {
 public:
  using RepType = Rep;
  static constexpr Rep kInvalid = std::numeric_limits<Rep>::max();

  constexpr Id() noexcept = default;
  constexpr explicit Id(Rep value) noexcept : value_(value) {}

  [[nodiscard]] constexpr Rep value() const noexcept { return value_; }
  [[nodiscard]] constexpr bool valid() const noexcept { return value_ != kInvalid; }

  friend constexpr bool operator==(Id lhs, Id rhs) noexcept = default;
  friend constexpr std::strong_ordering operator<=>(Id lhs, Id rhs) noexcept = default;

 private:
  Rep value_ = kInvalid;
};

struct FileTag;
struct UnitTag;
struct SymbolTag;
struct TypeTag;
struct HirTag;
struct ExprTag;
struct StmtTag;
struct LocalTag;
struct FuncTag;
struct BlockTag;
struct MirLocalTag;
struct PlaceTag;
struct RootTag;
struct InternedStringTag;

using FileId = Id<FileTag>;
using UnitId = Id<UnitTag>;
using SymbolId = Id<SymbolTag>;
using TypeId = Id<TypeTag>;
using HirId = Id<HirTag>;
using HirExprId = Id<ExprTag>;
using HirStmtId = Id<StmtTag>;
using LocalId = Id<LocalTag>;  // index into one function's local table
using FuncId = Id<FuncTag>;    // unit-level function index (HIR and MIR share the order)
using BlockId = Id<BlockTag>;  // index into one MIR function's block table
using MirLocalId = Id<MirLocalTag>;
using PlaceId = Id<PlaceTag>;
using RootId = Id<RootTag>;
using InternedString = Id<InternedStringTag>;

}  // namespace muc

template <class Tag, class Rep>
struct std::hash<muc::Id<Tag, Rep>> {
  std::size_t operator()(muc::Id<Tag, Rep> id) const noexcept {
    return std::hash<Rep>{}(id.value());
  }
};
