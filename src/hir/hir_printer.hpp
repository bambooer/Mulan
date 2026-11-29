// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 Zhang Guolong

// owns:      a deterministic textual dump of HIR for debugging and golden tests
// not:       serialization/caching (a versioned format lands with incrementality)
// pass:      hir
// concept:   HIR dump

#pragma once

#include <string>

#include "hir/hir.hpp"
#include "types/type_table.hpp"

namespace muc {

class StringInterner;

[[nodiscard]] std::string print_hir(const hir::HirUnit& unit, const TypeTable& types,
                                    const StringInterner& interner);

}  // namespace muc
