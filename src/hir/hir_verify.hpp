// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 Zhang Guolong

// owns:      HIR invariants that must hold before lowering
// not:       user-facing diagnostics; a verifier failure is an internal compiler error
// pass:      hir
// concept:   HIR verification

#pragma once

#include <optional>
#include <string>

#include "hir/hir.hpp"
#include "types/type_table.hpp"

namespace muc {

// Returns the first violated invariant, or nullopt when the unit is well formed. Expects a unit
// built without user errors (the driver stops before verification otherwise).
[[nodiscard]] std::optional<std::string> verify_hir(const hir::HirUnit& unit,
                                                    const TypeTable& types);

}  // namespace muc
