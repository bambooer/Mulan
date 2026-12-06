// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 Zhang Guolong

// owns:      brace-delimited `#if`/`#elif`/`#else` arm splicing plus `#error`/`#warning`/`#hint`/`#assert`
// not:       target/build query constants (std.comptime) or parsing
// pass:      source (before parse)
// concept:   conditional compilation

#pragma once

#include <cstdint>
#include <functional>
#include <map>
#include <string>
#include <string_view>

#include "config/build_config.hpp"
#include "config/target_info.hpp"
#include "diag/diagnostic_sink.hpp"
#include "source/source_manager.hpp"
#include "syntax/lex/token.hpp"

namespace muc {

// A unit-level compile-time constant exported to directive conditions of units that `use` it.
struct UnitConstValue {
  bool is_bool = false;
  std::int64_t integer = 0;
  bool boolean = false;
  int bits = 64;
  bool is_unsigned = false;
};
using UnitConstTable = std::map<std::string, UnitConstValue>;
// Unit name (as written in `use`) -> its exported constants.
using UnitConstMap = std::map<std::string, UnitConstTable>;

// Removes directive lines and inactive arm content from a token stream. Arms are brace-delimited
// (`#if cond { ... }`); there is no `#endif`. Directive conditions are constant expressions over
// bool/int/string literals and the usual operators plus the target/build constants of S18.5.R07.
// `unit_consts` holds constants of already-loaded units; a unit's constants become visible to
// conditions after its `use` line (text order).
// Errors are reported to the sink.
[[nodiscard]] TokenStream splice_directives(const TokenStream& tokens,
                                            const SourceManager& sources,
                                            const TargetInfo& target, const BuildConfig& build,
                                            const std::map<std::string, std::string>& defines,
                                            DiagnosticSink& diag);
// When a top-level use is selected, on_use may load that unit and populate unit_consts
// before evaluation continues. Names in a grouped import are visited in source order.
[[nodiscard]] TokenStream splice_directives(const TokenStream& tokens,
                                            const SourceManager& sources,
                                            const TargetInfo& target, const BuildConfig& build,
                                            const std::map<std::string, std::string>& defines,
                                            const UnitConstMap& unit_consts,
                                            DiagnosticSink& diag,
                                            const std::function<void(std::string_view)>& on_use = {});

}  // namespace muc
