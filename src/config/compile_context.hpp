// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 Zhang Guolong

// owns:      the per-compilation configuration bundle every pass receives
// not:       pass state or caches; those belong to the pass manager
// pass:      config onwards
// concept:   compilation context

#pragma once

#include "config/build_config.hpp"
#include "config/language_options.hpp"
#include "config/target_info.hpp"

namespace muc {

class DiagnosticSink;

// INVARIANT: constructed once per compilation, then immutable except for `diag`. Passes take
// `const CompileContext&`; a reference member stays writable through a const context.
struct CompileContext {
  TargetInfo target;
  BuildConfig build;
  LanguageOptions lang;
  DiagnosticSink& diag;
};

}  // namespace muc
