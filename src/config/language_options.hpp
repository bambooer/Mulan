// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 Zhang Guolong

// owns:      language-level strictness and warning policy
// not:       safe/unsafe region decisions (they are syntax, not a build option)
// pass:      config onwards
// concept:   language policy

#pragma once

namespace muc {

enum class WarningPolicy { Allow, Warn, Error };

struct LanguageOptions {
  // 0.1 has no "unsafe by default" mode: unsafe must always be written explicitly.
  bool safe_default = true;
  WarningPolicy warnings = WarningPolicy::Warn;
  // Reject constructs that are compilable but suspicious (e.g. an empty SAFETY comment).
  bool strict = false;
};

}  // namespace muc
