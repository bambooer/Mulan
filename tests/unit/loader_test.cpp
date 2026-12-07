// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 Zhang Guolong

// owns:      unit tests for load/unit_loader.hpp (use resolution, cycles, dedupe)
// not:       cross-unit visibility (HIR builder)
// pass:      tests
// concept:   units

#include <chrono>
#include <filesystem>
#include <fstream>
#include <map>
#include <string>

#include "base/string_interner.hpp"
#include "config/build_config.hpp"
#include "config/target_info.hpp"
#include "diag/diagnostic_sink.hpp"
#include "load/unit_loader.hpp"
#include "source/source_manager.hpp"
#include "test_framework.hpp"

namespace {

struct TempDir {
  std::filesystem::path path;

  TempDir() {
    const auto stamp = std::chrono::steady_clock::now().time_since_epoch().count();
    path = std::filesystem::temp_directory_path() /
           ("muc_units_" + std::to_string(stamp));
    std::filesystem::create_directories(path);
  }
  ~TempDir() {
    std::error_code ignored;
    std::filesystem::remove_all(path, ignored);
  }

  void write(const std::string& name, const std::string& contents) const {
    std::ofstream out(path / name, std::ios::binary);
    out << contents;
  }
};

struct Loaded {
  muc::SourceManager sources;
  muc::DiagnosticSink diag;
  muc::StringInterner interner;
  muc::TargetInfo target;
  muc::BuildConfig build;
  muc::LoadedUnits units;

  explicit Loaded(const std::filesystem::path& entry)
      : target(muc::host_target()),
        units(muc::load_units(entry, sources, interner, target, build, {}, diag)) {}
};

}  // namespace

MU_TEST(loader, loads_dependencies_before_the_entry) {
  TempDir dir;
  dir.write("dep.mu", "int inc(int x) { return x + 1; }\n");
  dir.write("main.mu", "use dep;\nint main() { return inc(1) - 2; }\n");

  Loaded loaded(dir.path / "main.mu");
  CHECK(loaded.units.ok);
  CHECK_EQ(loaded.units.units.size(), 2u);
  CHECK_EQ(loaded.units.entry_index, 1u);
  CHECK_EQ(loaded.units.units[1].used_units.size(), 1u);
  CHECK_EQ(loaded.units.units[1].used_units[0], 0u);
  CHECK(!loaded.diag.has_errors());
}

MU_TEST(loader, deduplicates_shared_dependencies) {
  TempDir dir;
  dir.write("c.mu", "int helper() { return 7; }\n");
  dir.write("a.mu", "use c;\nint fa() { return helper(); }\n");
  dir.write("b.mu", "use c;\nint fb() { return helper(); }\n");
  dir.write("main.mu", "use a;\nuse b;\nint main() { return fa() + fb() - 14; }\n");

  Loaded loaded(dir.path / "main.mu");
  CHECK(loaded.units.ok);
  CHECK_EQ(loaded.units.units.size(), 4u);  // c, a, b, main
  CHECK(!loaded.diag.has_errors());
}

MU_TEST(loader, reports_missing_units) {
  TempDir dir;
  dir.write("main.mu", "use missing;\nint main() { return 0; }\n");
  Loaded loaded(dir.path / "main.mu");
  CHECK(!loaded.units.ok);
  CHECK(loaded.diag.has_errors());
}

MU_TEST(loader, reports_use_cycles) {
  TempDir dir;
  dir.write("a.mu", "use b;\nint fa() { return 1; }\n");
  dir.write("b.mu", "use a;\nint fb() { return 2; }\n");
  Loaded loaded(dir.path / "a.mu");
  CHECK(!loaded.units.ok);
  CHECK(loaded.diag.has_errors());
}

MU_TEST(loader, supports_dotted_unit_names) {
  TempDir dir;
  std::filesystem::create_directories(dir.path / "pkg");
  dir.write("pkg/math.mu", "public unit;\nint two() { return 2; }\n");
  dir.write("main.mu", "use pkg.math;\nint main() { return two(); }\n");

  Loaded loaded(dir.path / "main.mu");
  CHECK(loaded.units.ok);
  CHECK_EQ(loaded.units.units.size(), 2u);
}

MU_TEST(loader, does_not_evaluate_mixed_bool_integer_unit_comparison) {
  TempDir dir;
  dir.write("flags.mu",
            "public unit flags;\n"
            "public const bool INVALID = true == 1;\n");
  dir.write("main.mu",
            "use flags;\n"
            "#if INVALID { int selected() { return 0; } }\n"
            "#else { int fallback() { return 1; } }\n");
  Loaded loaded(dir.path / "main.mu");
  CHECK(!loaded.units.ok);
  CHECK(loaded.diag.has_errors());
}

MU_TEST(loader, does_not_evaluate_boolean_arithmetic_as_integer) {
  TempDir dir;
  dir.write("flags.mu",
            "public unit flags;\n"
            "public const int INVALID = true + 1;\n");
  dir.write("main.mu",
            "use flags;\n"
            "#if INVALID == 1 { int selected() { return 0; } }\n");
  Loaded loaded(dir.path / "main.mu");
  CHECK(!loaded.units.ok);
  CHECK(loaded.diag.has_errors());
}

MU_TEST(loader, does_not_evaluate_logical_not_on_integer_unit_constant) {
  TempDir dir;
  dir.write("flags.mu",
            "public unit flags;\n"
            "public const bool INVALID = not 1;\n");
  dir.write("main.mu", "use flags;\n#if INVALID { int selected() { return 0; } }\n");
  Loaded loaded(dir.path / "main.mu");
  CHECK(!loaded.units.ok);
  CHECK(loaded.diag.has_errors());
}

MU_TEST(loader, does_not_evaluate_relational_comparison_on_boolean_constants) {
  TempDir dir;
  dir.write("flags.mu",
            "public unit flags;\n"
            "public const bool INVALID = true < false;\n");
  dir.write("main.mu", "use flags;\n#if INVALID { int selected() { return 0; } }\n");
  Loaded loaded(dir.path / "main.mu");
  CHECK(!loaded.units.ok);
  CHECK(loaded.diag.has_errors());
}

MU_TEST(loader, does_not_evaluate_bitwise_operations_on_boolean_constants) {
  TempDir dir;
  dir.write("flags.mu",
            "public unit flags;\n"
            "public const int INVALID = true & 1;\n");
  dir.write("main.mu", "use flags;\n#if INVALID == 0 { int selected() { return 0; } }\n");
  Loaded loaded(dir.path / "main.mu");
  CHECK(!loaded.units.ok);
  CHECK(loaded.diag.has_errors());
}

MU_TEST(loader, does_not_negate_boolean_unit_constants_as_integers) {
  TempDir dir;
  dir.write("flags.mu",
            "public unit flags;\n"
            "public const int INVALID = -true;\n");
  dir.write("main.mu", "use flags;\n#if INVALID == 0 { int selected() { return 0; } }\n");
  Loaded loaded(dir.path / "main.mu");
  CHECK(!loaded.units.ok);
  CHECK(loaded.diag.has_errors());
}

MU_TEST(loader, does_not_evaluate_logical_operators_with_integer_operands) {
  TempDir dir;
  dir.write("flags.mu",
            "public unit flags;\n"
            "public const bool INVALID = true and 1;\n");
  dir.write("main.mu", "use flags;\n#if INVALID { int selected() { return 0; } }\n");
  Loaded loaded(dir.path / "main.mu");
  CHECK(!loaded.units.ok);
  CHECK(loaded.diag.has_errors());
}
