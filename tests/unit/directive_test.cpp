// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 Zhang Guolong

// owns:      unit tests for source/directive.hpp (#if splicing and directive diagnostics)
// not:       parsing or codegen
// pass:      tests
// concept:   conditional compilation

#include <string>
#include <string_view>
#include <utility>

#include "diag/diagnostic_sink.hpp"
#include "source/directive.hpp"
#include "source/source_manager.hpp"
#include "syntax/lex/lexer.hpp"
#include "test_framework.hpp"

namespace {

struct Spliced {
  muc::SourceManager sources;
  muc::DiagnosticSink diag;
  muc::FileId file;
  muc::TokenStream tokens;

  explicit Spliced(std::string text) {
    file = sources.add_file("test.mu", std::move(text));
    muc::TokenStream raw = muc::Lexer(sources, file, diag).tokenize();
    tokens = muc::splice_directives(raw, sources, diag);
  }

  [[nodiscard]] bool has(std::string_view text) const {
    for (const muc::Token& token : tokens.tokens) {
      if (sources.text(token.span) == text) return true;
    }
    return false;
  }
};

}  // namespace

MU_TEST(directives, removes_inactive_branches) {
  Spliced spliced(
      "#if false\n"
      "int dead;\n"
      "#else\n"
      "int live;\n"
      "#endif\n");
  CHECK(!spliced.diag.has_errors());
  CHECK(!spliced.has("dead"));
  CHECK(spliced.has("live"));
}

MU_TEST(directives, supports_elif_chains_and_nesting) {
  Spliced spliced(
      "#if false\n"
      "int a;\n"
      "#elif true\n"
      "  #if true\n"
      "  int b;\n"
      "  #endif\n"
      "#endif\n");
  CHECK(!spliced.diag.has_errors());
  CHECK(!spliced.has("a"));
  CHECK(spliced.has("b"));
}

MU_TEST(directives, evaluates_constant_expressions) {
  Spliced spliced(
      "#if 1 + 2 * 3 == 7 and \"ab\" < \"ac\"\n"
      "int yes;\n"
      "#endif\n"
      "#if not false\n"
      "int also;\n"
      "#endif\n");
  CHECK(!spliced.diag.has_errors());
  CHECK(spliced.has("yes"));
  CHECK(spliced.has("also"));
}

MU_TEST(directives, reports_errors_only_in_active_regions) {
  Spliced spliced(
      "#if false\n"
      "#error \"hidden\"\n"
      "#endif\n"
      "#error \"visible\"\n");
  CHECK(spliced.diag.has_errors());
  CHECK_EQ(spliced.diag.error_count(), 1u);
  CHECK(spliced.diag.diagnostics()[0].message.find("visible") != std::string::npos);
}

MU_TEST(directives, warning_and_hint_use_their_severities) {
  Spliced spliced("#warning \"careful\"\n#hint \"try this\"\n");
  CHECK(!spliced.diag.has_errors());
  CHECK_EQ(spliced.diag.warning_count(), 1u);
  CHECK_EQ(spliced.diag.diagnostics().size(), 2u);
  CHECK(spliced.diag.diagnostics()[1].severity == muc::Severity::Hint);
}

MU_TEST(directives, assert_checks_the_condition) {
  Spliced ok("#assert 1 + 1 == 2 : \"math\"\n");
  CHECK(!ok.diag.has_errors());

  Spliced failed("#assert false : \"boom\"\n");
  CHECK(failed.diag.has_errors());
  CHECK(failed.diag.diagnostics()[0].message.find("boom") != std::string::npos);
}

MU_TEST(directives, rejects_malformed_directives) {
  CHECK(Spliced("#if 1\nint x;\n#endif\n").diag.has_errors());       // non-bool condition
  CHECK(Spliced("#wat\n").diag.has_errors());                        // unknown directive
  CHECK(Spliced("#if true\nint x;\n").diag.has_errors());            // unterminated
  CHECK(Spliced("#endif\n").diag.has_errors());                      // stray endif
}
