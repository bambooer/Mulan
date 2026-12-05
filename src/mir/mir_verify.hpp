// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 Zhang Guolong

// owns:      MIR invariants: CFG shape, types, and definite initialization
// not:       user-facing diagnostics; failure is an internal compiler error
// pass:      mir
// concept:   MIR verification

#pragma once

#include <cstdint>
#include <optional>
#include <string>
#include <unordered_set>

#include "mir/mir.hpp"
#include "types/type_table.hpp"

namespace muc {

// Returns the first violated invariant, or nullopt when the unit is well formed. Drop/guard/
// check/EH invariants are added together with those MIR features. `dtor_types` lists the
// types that declare a user destructor (the type table cannot see them).
[[nodiscard]] std::optional<std::string> verify_mir(
    const mir::MirUnit& unit, const TypeTable& types,
    const std::unordered_set<std::uint32_t>* dtor_types = nullptr);

}  // namespace muc
