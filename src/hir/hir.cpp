// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 Zhang Guolong

// owns:      HirUnit storage operations
// not:       see hir/hir.hpp
// pass:      hir
// concept:   HIR

#include "hir/hir.hpp"

#include <utility>

namespace muc::hir {

HirExprId HirUnit::add_expr(TypeId type, Span span, HirExprData data) {
  const HirId id = next_id();
  const std::size_t index = exprs_.add(HirExpr{id, type, span, std::move(data)});
  return HirExprId{static_cast<std::uint32_t>(index)};
}

HirStmtId HirUnit::add_stmt(Span span, HirStmtData data) {
  const HirId id = next_id();
  const std::size_t index = stmts_.add(HirStmt{id, span, std::move(data)});
  return HirStmtId{static_cast<std::uint32_t>(index)};
}

FuncId HirUnit::add_function(HirFunction function) {
  function.id = next_id();
  functions.push_back(std::move(function));
  return FuncId{static_cast<std::uint32_t>(functions.size() - 1)};
}

}  // namespace muc::hir
