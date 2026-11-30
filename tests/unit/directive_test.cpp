// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 Zhang Guolong

// owns:      unit tests for source/directive.hpp (#if splicing and directive diagnostics)
// not:       parsing or codegen
// pass:      tests
// concept:   conditional compilation

#include <map>
#include <string>
#include <string_view>
#include <utility>

#include "config/build_config.hpp"
#include "config/target_info.hpp"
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
  std::map<std::string, std::string> defines;

  explicit Spliced(std::string text)
      : Spliced(std::move(text), muc::host_target(), muc::BuildConfig{}) {}

  Spliced(std::string text, muc::TargetInfo target, muc::BuildConfig build,
          std::map<std::string, std::string> defines = {})
      : defines(std::move(defines)) {
    file = sources.add_file("test.mu", std::move(text));
    muc::TokenStream raw = muc::Lexer(sources, file, diag).tokenize();
    tokens = muc::splice_directives(raw, sources, target, build, this->defines, diag);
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

  Spliced semicolon("#assert 1 == 1;\n");
  CHECK(!semicolon.diag.has_errors());

  Spliced failed("#assert false : \"boom\"\n");
  CHECK(failed.diag.has_errors());
  CHECK(failed.diag.diagnostics()[0].message.find("boom") != std::string::npos);
}

MU_TEST(directives, uses_target_and_build_constants) {
  const muc::TargetInfo windows = muc::parse_target("x86_64-pc-windows-msvc").value();
  const muc::TargetInfo linux = muc::parse_target("aarch64-unknown-linux-gnu").value();
  const muc::BuildConfig debug = muc::BuildConfig::debug();
  const muc::BuildConfig release = muc::BuildConfig::release();

  const std::string condition =
      "use std.comptime;\n"
      "#if target_os == TargetOS.Windows and target_arch == TargetArch.X86_64 "
      "and target_pointer_bits == 64 and is_debug_build\nint win;\n#endif\n";
  Spliced on_windows(condition, windows, debug);
  CHECK(!on_windows.diag.has_errors());
  CHECK(on_windows.has("win"));

  Spliced on_linux(condition, linux, release);
  CHECK(!on_linux.diag.has_errors());
  CHECK(!on_linux.has("win"));

  Spliced release_only(
      "use std.comptime;\n#if is_debug_build\nint dbg;\n#else\nint rel;\n#endif\n", windows,
      release);
  CHECK(!release_only.diag.has_errors());
  CHECK(release_only.has("rel"));

  muc::BuildConfig single_thread = muc::BuildConfig::debug();
  single_thread.single_thread = true;
  Spliced single("use std.comptime;\n#if is_single_threaded\nint st;\n#endif\n", windows,
                 single_thread);
  CHECK(!single.diag.has_errors());
  CHECK(single.has("st"));

  Spliced bad("use std.comptime;\n#if TargetOS.Plan9 == target_os\n#endif\n", windows, debug);
  CHECK(bad.diag.has_errors());
}

MU_TEST(directives, comptime_names_require_use) {
  const muc::TargetInfo windows = muc::parse_target("x86_64-pc-windows-msvc").value();
  const muc::BuildConfig build = muc::BuildConfig::debug();

  CHECK(Spliced("#if target_os == TargetOS.Windows\n#endif\n", windows, build).diag.has_errors());
  CHECK(Spliced("#if is_defined(\"X\")\n#endif\n", windows, build).diag.has_errors());
  // A `use` after the directive does not retroactively apply.
  CHECK(Spliced("#if is_debug_build\n#endif\nuse std.comptime;\n", windows, build)
            .diag.has_errors());
  // A `use` in an inactive region does not count.
  CHECK(Spliced("#if false\nuse std.comptime;\n#endif\n#if is_debug_build\n#endif\n", windows,
                build)
            .diag.has_errors());
}

MU_TEST(directives, supports_user_defines) {
  const muc::TargetInfo windows = muc::parse_target("x86_64-pc-windows-msvc").value();
  const muc::BuildConfig build = muc::BuildConfig::debug();

  Spliced defined("use std.comptime;\n#if is_defined(\"FEATURE\")\nint f;\n#endif\n", windows,
                  build, {{"FEATURE", "1"}});
  CHECK(!defined.diag.has_errors());
  CHECK(defined.has("f"));

  Spliced undefined("use std.comptime;\n#if is_defined(\"FEATURE\")\nint f;\n#endif\n",
                    windows, build);
  CHECK(!undefined.has("f"));

  Spliced level(
      "use std.comptime;\n#if get_define_int(\"LEVEL\") >= 3\nint hi;\n#endif\n", windows,
      build, {{"LEVEL", "3"}});
  CHECK(!level.diag.has_errors());
  CHECK(level.has("hi"));

  Spliced missing(
      "use std.comptime;\n#if get_define_int(\"NOPE\") == 0\nint zero;\n#endif\n", windows,
      build);
  CHECK(!missing.diag.has_errors());
  CHECK(missing.has("zero"));

  Spliced text(
      "use std.comptime;\n#if get_define_string(\"NAME\") == \"mulan\"\nint ok;\n#endif\n",
      windows, build, {{"NAME", "mulan"}});
  CHECK(!text.diag.has_errors());
  CHECK(text.has("ok"));

  Spliced absent(
      "use std.comptime;\n#if get_define_string(\"NONE\") == \"\"\nint empty;\n#endif\n",
      windows, build);
  CHECK(!absent.diag.has_errors());
  CHECK(absent.has("empty"));

  Spliced bad("use std.comptime;\n#if get_define_int(\"BAD\")\n#endif\n", windows, build,
              {{"BAD", "x"}});
  CHECK(bad.diag.has_errors());
}

MU_TEST(directives, rejects_malformed_directives) {
  CHECK(Spliced("#if 1\nint x;\n#endif\n").diag.has_errors());       // non-bool condition
  CHECK(Spliced("#wat\n").diag.has_errors());                        // unknown directive
  CHECK(Spliced("#if true\nint x;\n").diag.has_errors());            // unterminated
  CHECK(Spliced("#endif\n").diag.has_errors());                      // stray endif
}
