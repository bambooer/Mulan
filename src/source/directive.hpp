// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 Zhang Guolong

// owns:      brace-delimited `#if`/`#elif`/`#else` arm splicing plus `#error`/`#warning`/`#hint`/`#assert`
// not:       target/build query constants (std.comptime) or parsing
// pass:      source (before parse)
// concept:   conditional compilation

#pragma once

#include <map>
#include <string>

#include "config/build_config.hpp"
#include "config/target_info.hpp"
#include "diag/diagnostic_sink.hpp"
#include "source/source_manager.hpp"
#include "syntax/lex/token.hpp"

namespace muc {

// Removes directive lines and inactive arm content from a token stream. Arms are brace-delimited
// (`#if cond { ... }`); there is no `#endif`. Directive conditions are constant expressions over
// bool/int/string literals and the usual operators plus the target/build constants of S18.5.R07.
// Errors are reported to the sink.
[[nodiscard]] TokenStream splice_directives(const TokenStream& tokens,
                                            const SourceManager& sources,
                                            const TargetInfo& target, const BuildConfig& build,
                                            const std::map<std::string, std::string>& defines,
                                            DiagnosticSink& diag);

}  // namespace muc
