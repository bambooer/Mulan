// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 Zhang Guolong

// owns:      `#if`/`#elif`/`#else`/`#endif` splicing plus `#error`/`#warning`/`#hint`/`#assert`
// not:       target/build query constants (std.comptime) or parsing
// pass:      source (before parse)
// concept:   conditional compilation

#pragma once

#include "diag/diagnostic_sink.hpp"
#include "source/source_manager.hpp"
#include "syntax/lex/token.hpp"

namespace muc {

// Removes directive lines and inactive regions from a token stream. Directive conditions are
// constant expressions over bool/int/string literals and the usual operators; target/build
// query constants are not wired up yet. Errors are reported to the sink.
[[nodiscard]] TokenStream splice_directives(const TokenStream& tokens,
                                            const SourceManager& sources, DiagnosticSink& diag);

}  // namespace muc
