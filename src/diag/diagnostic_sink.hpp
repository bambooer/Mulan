// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 Zhang Guolong

// owns:      collecting diagnostics and rendering them as text or JSON
// not:       deciding what to diagnose (passes) or failing the build (driver)
// pass:      diag onwards
// concept:   diagnostic output

#pragma once

#include <cstddef>
#include <string>
#include <vector>

#include "diag/diagnostic.hpp"

namespace muc {

class SourceManager;

class DiagnosticSink {
 public:
  // INVARIANT: diagnostics are stored in report order, which is deterministic because passes
  // run in a deterministic order; the sink never sorts or deduplicates.
  void report(Diagnostic diagnostic);

  [[nodiscard]] bool has_errors() const noexcept { return errors_ > 0; }
  [[nodiscard]] std::size_t error_count() const noexcept { return errors_; }
  [[nodiscard]] std::size_t warning_count() const noexcept { return warnings_; }
  [[nodiscard]] const std::vector<Diagnostic>& diagnostics() const noexcept {
    return diagnostics_;
  }

  // `file:line:column: error[CODE]: message`, a source snippet with a caret when a primary
  // span is present, then secondary locations, notes, and help.
  [[nodiscard]] std::string render_text(const SourceManager& sources) const;

  // Stable schema: keys are always present; "primary"/"help" are null when absent.
  [[nodiscard]] std::string render_json(const SourceManager& sources) const;

  void clear();

 private:
  std::vector<Diagnostic> diagnostics_;
  std::size_t errors_ = 0;
  std::size_t warnings_ = 0;
};

}  // namespace muc
