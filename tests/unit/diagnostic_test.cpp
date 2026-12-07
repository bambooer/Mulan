// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 Zhang Guolong

// owns:      unit tests for diag/diagnostic.hpp and diag/diagnostic_sink.hpp
// not:       compiler behavior
// pass:      tests
// concept:   diagnostic output

#include <string>
#include <utility>

#include "diag/diagnostic.hpp"
#include "diag/diagnostic_sink.hpp"
#include "source/source_manager.hpp"
#include "test_framework.hpp"

MU_TEST(diagnostic, registry_has_stable_codes_and_severities) {
  const muc::DiagInfo& info = muc::diag_info(muc::DiagId::InvalidTarget);
  CHECK_EQ(std::string(info.code), std::string("E_INVALID_TARGET"));
  CHECK(info.severity == muc::Severity::Error);
  CHECK(muc::make_diagnostic(muc::DiagId::WarningDirective).severity == muc::Severity::Warning);
  CHECK(muc::make_diagnostic(muc::DiagId::HintDirective).severity == muc::Severity::Hint);
}

MU_TEST(diagnostic, uses_default_message_only_when_none_is_given) {
  CHECK_EQ(muc::make_diagnostic(muc::DiagId::SourceNotFound).message,
           std::string("source file not found"));
  CHECK_EQ(muc::make_diagnostic(muc::DiagId::SourceNotFound, "a.mu: missing").message,
           std::string("a.mu: missing"));
}

MU_TEST(diagnostic_sink, counts_by_severity_and_preserves_report_order) {
  muc::DiagnosticSink sink;
  sink.report(muc::make_diagnostic(muc::DiagId::SourceNotFound));
  sink.report(muc::make_diagnostic(muc::DiagId::WarningDirective));
  sink.report(muc::make_diagnostic(muc::DiagId::HintDirective));

  CHECK(sink.has_errors());
  CHECK_EQ(sink.error_count(), 1u);
  CHECK_EQ(sink.warning_count(), 1u);
  CHECK_EQ(sink.diagnostics().size(), 3u);
  CHECK(sink.diagnostics()[0].id == muc::DiagId::SourceNotFound);
  CHECK(sink.diagnostics()[2].id == muc::DiagId::HintDirective);

  sink.clear();
  CHECK(!sink.has_errors());
  CHECK_EQ(sink.diagnostics().size(), 0u);
}

MU_TEST(diagnostic_sink, text_render_has_location_snippet_and_caret) {
  muc::SourceManager sources;
  const muc::FileId file = sources.add_file("a.mu", "let value = other;\n");

  muc::Diagnostic diagnostic =
      muc::make_diagnostic(muc::DiagId::InternalError, "unknown name 'other'");
  diagnostic.primary = muc::Span{file, 12, 17};
  diagnostic.notes.push_back("the name was not declared in this scope");
  diagnostic.help = "did you mean 'other_'?";
  muc::DiagnosticSink sink;
  sink.report(diagnostic);

  const std::string text = sink.render_text(sources);
  CHECK(text.find("a.mu:1:13: error[E_INTERNAL]: unknown name 'other'") != std::string::npos);
  CHECK(text.find("let value = other;") != std::string::npos);
  CHECK(text.find("^^^^^") != std::string::npos);
  CHECK(text.find("note: the name was not declared in this scope") != std::string::npos);
  CHECK(text.find("help: did you mean 'other_'?") != std::string::npos);
}

MU_TEST(diagnostic_sink, text_render_without_a_span_has_no_gutter) {
  muc::SourceManager sources;
  muc::DiagnosticSink sink;
  sink.report(muc::make_diagnostic(muc::DiagId::SourceNotFound, "a.mu: missing"));
  CHECK_EQ(sink.render_text(sources), std::string("error[E_SOURCE_NOT_FOUND]: a.mu: missing\n"));
}

MU_TEST(diagnostic_sink, text_render_aligns_caret_across_tabs) {
  muc::SourceManager sources;
  const muc::FileId file = sources.add_file("tabs.mu", "\tvalue\n");
  muc::Diagnostic diagnostic = muc::make_diagnostic(muc::DiagId::InternalError, "off");
  diagnostic.primary = muc::Span{file, 1, 6};
  muc::DiagnosticSink sink;
  sink.report(diagnostic);

  const std::string text = sink.render_text(sources);
  // The tab expands to four spaces, so the caret sits under 'v' (display column 4).
  CHECK(text.find("   |     ^^^^^") != std::string::npos);
}

MU_TEST(diagnostic_sink, json_render_has_stable_fields_and_escaping) {
  muc::SourceManager sources;
  const muc::FileId file = sources.add_file("a.mu", "let value = other;\n");

  muc::Diagnostic diagnostic =
      muc::make_diagnostic(muc::DiagId::InternalError, "say \"hi\"\nthen stop");
  diagnostic.primary = muc::Span{file, 12, 17};
  muc::DiagnosticSink sink;
  sink.report(diagnostic);

  const std::string json = sink.render_json(sources);
  CHECK(json.find("\"id\": \"E_INTERNAL\"") != std::string::npos);
  CHECK(json.find("\"severity\": \"error\"") != std::string::npos);
  CHECK(json.find("\"message\": \"say \\\"hi\\\"\\nthen stop\"") != std::string::npos);
  CHECK(json.find("\"line\": 1, \"column\": 13, \"length\": 5") != std::string::npos);
  CHECK(json.find("\"primary\": null") == std::string::npos);
  CHECK(json.find("\"help\": null") != std::string::npos);
}

MU_TEST(diagnostic_sink, json_render_without_span_uses_null) {
  muc::SourceManager sources;
  muc::DiagnosticSink sink;
  sink.report(muc::make_diagnostic(muc::DiagId::SourceNotFound));
  const std::string json = sink.render_json(sources);
  CHECK(json.find("\"primary\": null") != std::string::npos);
  CHECK(json.find("\"secondary\": []") != std::string::npos);
  CHECK(json.find("\"notes\": []") != std::string::npos);
}

MU_TEST(diagnostics, caret_alignment_uses_one_cell_for_latin_accented_characters) {
  muc::SourceManager sources;
  const muc::FileId file = sources.add_file("unicode.mu", "é@");
  muc::DiagnosticSink diag;
  muc::Diagnostic diagnostic =
      muc::make_diagnostic(muc::DiagId::LexInvalidCharacter, "invalid character");
  diagnostic.primary = muc::Span{file, 2, 3};
  diag.report(std::move(diagnostic));
  const std::string rendered = diag.render_text(sources);
  CHECK(rendered.find("  |  ^") != std::string::npos);
}
