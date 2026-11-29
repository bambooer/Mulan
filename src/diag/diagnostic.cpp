// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 Zhang Guolong

// owns:      the diagnostic ID registry and Diagnostic construction
// not:       see diag/diagnostic.hpp
// pass:      diag onwards
// concept:   diagnostic

#include "diag/diagnostic.hpp"

#include <array>
#include <cassert>
#include <utility>

namespace muc {
namespace {

constexpr std::array<DiagInfo, 13> kDiagnostics{{
    {DiagId::InvalidTarget, Severity::Error, "E_INVALID_TARGET", "invalid target triple"},
    {DiagId::UnsupportedTarget, Severity::Error, "E_UNSUPPORTED_TARGET", "unsupported target"},
    {DiagId::EhDisabled, Severity::Error, "E_EH_DISABLED",
     "exceptions are disabled for this target"},
    {DiagId::CAbiType, Severity::Error, "E_C_ABI_TYPE", "type is not C ABI compatible"},
    {DiagId::AtomicUnsupported, Severity::Error, "E_ATOMIC_UNSUPPORTED",
     "atomic width is not supported on this target"},
    {DiagId::DsoBoundary, Severity::Error, "E_DSO_BOUNDARY",
     "operation crosses a dynamic library boundary"},
    {DiagId::DebugAssertInNoexcept, Severity::Error, "E_DEBUG_ASSERT_IN_NOEXCEPT",
     "'debug_assert' is not allowed in a 'noexcept' function"},
    {DiagId::SourceNotFound, Severity::Error, "E_SOURCE_NOT_FOUND", "source file not found"},
    {DiagId::SourceIo, Severity::Error, "E_SOURCE_IO", "cannot read source file"},
    {DiagId::WarningDirective, Severity::Warning, "W_WARNING_DIRECTIVE", "warning"},
    {DiagId::HintDirective, Severity::Hint, "H_HINT_DIRECTIVE", "hint"},
    {DiagId::AssertFailed, Severity::Error, "E_ASSERT_FAILED", "assertion failed"},
    {DiagId::InternalError, Severity::Error, "E_INTERNAL", "internal compiler error"},
}};

}  // namespace

std::string_view severity_name(Severity severity) noexcept {
  switch (severity) {
    case Severity::Error: return "error";
    case Severity::Warning: return "warning";
    case Severity::Note: return "note";
    case Severity::Hint: return "hint";
  }
  return "unknown";
}

const DiagInfo& diag_info(DiagId id) noexcept {
  const auto index = static_cast<std::size_t>(id);
  assert(index < kDiagnostics.size());
  return kDiagnostics[index];
}

Diagnostic make_diagnostic(DiagId id, std::string message) {
  const DiagInfo& info = diag_info(id);
  Diagnostic diagnostic;
  diagnostic.id = id;
  diagnostic.severity = info.severity;
  diagnostic.message = message.empty() ? std::string(info.message) : std::move(message);
  return diagnostic;
}

}  // namespace muc
