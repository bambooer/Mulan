// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 Zhang Guolong

// owns:      a deterministic textual dump of MIR for debugging and golden tests
// not:       serialization/caching
// pass:      mir
// concept:   MIR dump

#pragma once

#include <string>

#include "mir/mir.hpp"
#include "types/type_table.hpp"

namespace muc {

class StringInterner;

[[nodiscard]] std::string print_mir(const mir::MirUnit& unit, const TypeTable& types,
                                    const StringInterner& interner);

}  // namespace muc
