// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 Zhang Guolong

// owns:      the muc command line, exit codes, and wiring of config/diag into user-visible output
// not:       compiler passes; the driver grows here as the pipeline lands
// pass:      driver
// concept:   driver

#include <cstdlib>
#include <exception>
#include <filesystem>
#include <iostream>
#include <map>
#include <string>
#include <string_view>
#include <unordered_set>
#include <vector>

#ifndef _WIN32
#include <sys/wait.h>
#endif

#include "base/string_interner.hpp"
#include "codegen/llvm_codegen.hpp"
#include "config/target_info.hpp"
#include "config/version.hpp"
#include "diag/diagnostic.hpp"
#include "diag/diagnostic_sink.hpp"
#include "hir/hir_builder.hpp"
#include "load/unit_loader.hpp"
#include "hir/hir_printer.hpp"
#include "hir/hir_verify.hpp"
#include "mir/mir_lower.hpp"
#include "mir/mir_printer.hpp"
#include "mir/mir_verify.hpp"
#include "source/directive.hpp"
#include "source/source_manager.hpp"
#include "syntax/ast/ast.hpp"
#include "syntax/lex/lexer.hpp"
#include "syntax/parse/parser.hpp"
#include "types/type_table.hpp"

namespace {

using muc::Result;
using muc::TargetErrorInfo;
using muc::TargetInfo;

constexpr int kExitOk = 0;
constexpr int kExitFailure = 1;
constexpr int kExitUsage = 2;

constexpr char kUsage[] =
    "Usage: muc <command>\n"
    "\n"
    "Commands:\n"
    "  --version              print the compiler version and build number\n"
    "  --list-targets         print every supported target triple\n"
    "  --dump-target [TRIPLE] print the resolved target facts (host when TRIPLE is absent)\n"
    "  --dump-tokens FILE     print the token stream of FILE\n"
    "  --check FILE           lex, parse, and lower FILE to HIR; report diagnostics\n"
    "  --dump-hir FILE        print the HIR of FILE\n"
    "  --verify-hir FILE      lower FILE to HIR and verify it\n"
    "  --dump-mir FILE        print the MIR of FILE\n"
    "  --verify-mir FILE      lower FILE to MIR and verify it\n"
    "  --dump-llvm FILE       print the LLVM IR of FILE\n"
    "  --dump-config          print target/build constants and user defines\n"
    "  --define NAME[=VALUE]  set a user define (repeatable)\n"
    "  -I DIR                 add a search root for use units (repeatable)\n"
    "  --max-nesting=N        set the parser/HIR nesting limit (1..512, default 256)\n"
    "  --release|--debug      select the build profile (default debug)\n"
    "  -g                     request debug info without changing is_debug_build\n"
    "  --single-thread        set is_single_threaded for the whole program\n"
    "  build FILE [-o OUT] [--run] [--cc C]\n"
    "                         compile and link FILE into an executable\n"
    "                         (--release: wrap signed overflow / mask shifts)\n"
    "  --help                 print this help\n";

int report_target_error(muc::DiagnosticSink& diag, const TargetErrorInfo& error) {
  muc::DiagId id = muc::DiagId::InvalidTarget;
  switch (error.kind) {
    case muc::TargetError::MalformedTriple:
    case muc::TargetError::UnknownArch:
    case muc::TargetError::UnknownOs:
    case muc::TargetError::UnknownAbi: id = muc::DiagId::InvalidTarget; break;
    case muc::TargetError::UnsupportedCombination: id = muc::DiagId::UnsupportedTarget; break;
  }
  diag.report(muc::make_diagnostic(id, error.message));
  return kExitFailure;
}

std::string escape_for_dump(std::string_view text) {
  std::string out;
  for (char ch : text) {
    switch (ch) {
      case '\n': out += "\\n"; break;
      case '\r': out += "\\r"; break;
      case '\t': out += "\\t"; break;
      case '\\': out += "\\\\"; break;
      default:
        if (static_cast<unsigned char>(ch) < 0x20) {
          static constexpr char kHex[] = "0123456789abcdef";
          out += "\\x";
          out += kHex[static_cast<unsigned char>(ch) >> 4];
          out += kHex[static_cast<unsigned char>(ch) & 0xF];
        } else {
          out.push_back(ch);
        }
        break;
    }
  }
  return out;
}

bool load_source(const char* path, muc::SourceManager& sources, muc::DiagnosticSink& diag,
                 muc::FileId& file) {
  auto loaded = sources.load_file(path);
  if (loaded) {
    file = loaded.value();
    return true;
  }
  const muc::DiagId id = loaded.error().kind == muc::LoadErrorKind::NotFound
                             ? muc::DiagId::SourceNotFound
                             : muc::DiagId::SourceIo;
  diag.report(muc::make_diagnostic(id, loaded.error().message));
  std::cerr << diag.render_text(sources);
  return false;
}

int dump_tokens(const char* path) {
  muc::SourceManager sources;
  muc::DiagnosticSink diag;
  muc::FileId file;
  if (!load_source(path, sources, diag, file)) return kExitFailure;

  muc::Lexer lexer(sources, file, diag);
  muc::TokenStream tokens = lexer.tokenize();
  for (const muc::Token& token : tokens.tokens) {
    const muc::LineColumn position = sources.line_column(token.span);
    std::cout << position.line << ':' << position.column << '\t'
              << muc::token_kind_name(token.kind) << '\t'
              << escape_for_dump(sources.text(token.span)) << '\n';
  }
  if (diag.has_errors()) {
    std::cerr << diag.render_text(sources);
    return kExitFailure;
  }
  return kExitOk;
}

// One front-end run: every command that needs more than tokens shares this pipeline.
// Library search roots collected from `-I`; the default `libs` root is always appended.
std::vector<std::filesystem::path> g_include_roots;
// Build profile shared by every command that accepts the build options (S18.5.R11).
muc::BuildConfig g_build_config;
bool g_debug_info_requested = false;
bool g_single_thread = false;
// Parser/HIR recursion cap; the CLI option may lower or raise it (bounded by kMaxNestingLimit).
std::uint32_t g_max_nesting = 256;
constexpr std::uint32_t kMaxNestingLimit = 512;

muc::BuildConfig selected_build_config() {
  muc::BuildConfig build = g_build_config;
  build.single_thread = g_single_thread;
  if (g_debug_info_requested) build.debug_info = true;
  return build;
}

struct FrontEnd {
  muc::SourceManager sources;
  muc::DiagnosticSink diag;
  muc::StringInterner interner;
  muc::TargetInfo target;
  muc::TypeTable types;
  muc::BuildConfig build = selected_build_config();
  std::map<std::string, std::string> defines;
  std::uint32_t max_nesting = 256;
  std::vector<muc::UnitSource> units;
  std::size_t entry_tokens = 0;
  muc::hir::HirUnit hir_unit;
  muc::mir::MirUnit mir_unit;

  FrontEnd() : target(muc::host_target()), types(target) {}

  [[nodiscard]] std::size_t token_count() const { return entry_tokens; }

  bool run(const char* path) {
    max_nesting = g_max_nesting;
    std::vector<std::filesystem::path> roots = g_include_roots;
    roots.emplace_back("libs");
    muc::LoadedUnits loaded = muc::load_units(path, sources, interner, target, build, defines,
                                              diag, roots, max_nesting);
    entry_tokens = loaded.entry_token_count;
    units = std::move(loaded.units);
    if (!loaded.ok) {
      if (!diag.diagnostics().empty()) std::cerr << diag.render_text(sources);
      return false;
    }

    std::vector<const muc::ast::Program*> programs;
    std::vector<std::vector<std::size_t>> uses;
    programs.reserve(units.size());
    uses.reserve(units.size());
    for (const muc::UnitSource& unit : units) {
      programs.push_back(&unit.program);
      uses.push_back(unit.used_units);
    }

    muc::HirBuilder builder(programs, uses, sources, interner, types, diag,
                            build.single_thread, max_nesting);
    builder.set_comptime_environment(target, build, defines);
    hir_unit = builder.build();
    if (report_user_errors()) return false;
    if (const auto error = muc::verify_hir(hir_unit, types)) {
      return report_internal("HIR verifier", *error);
    }

    mir_unit = muc::MirLowering(hir_unit, types, interner, build.overflow_checks).lower();
    std::unordered_set<std::uint32_t> dtor_types;
    dtor_types.reserve(hir_unit.destructors.size());
    for (const auto& [type, destructor] : hir_unit.destructors) {
      (void)destructor;
      dtor_types.insert(type);
    }
    if (const auto error = muc::verify_mir(mir_unit, types, &dtor_types)) {
      if (std::getenv("MUC_DUMP_ON_FAIL") != nullptr) {
        std::cerr << muc::print_mir(mir_unit, types, interner);
      }
      return report_internal("MIR verifier", *error);
    }
    return true;
  }

  bool report_user_errors() {
    if (diag.diagnostics().empty()) return false;
    std::cerr << diag.render_text(sources);
    return diag.has_errors();
  }

  static bool report_internal(const char* phase, const std::string& message) {
    std::cerr << "muc: internal error: " << phase << ": " << message << '\n';
    return false;
  }
};

enum class OutputMode { Check, DumpHir, VerifyHir, DumpMir, VerifyMir, DumpLlvm };

int run_front_end(const char* path, OutputMode mode,
                  const std::map<std::string, std::string>& defines) {
  FrontEnd front_end;
  front_end.defines = defines;
  if (!front_end.run(path)) return kExitFailure;

  switch (mode) {
    case OutputMode::DumpHir:
      std::cout << muc::print_hir(front_end.hir_unit, front_end.types, front_end.interner);
      return kExitOk;
    case OutputMode::VerifyHir:
      std::cout << "ok: HIR verified (" << front_end.hir_unit.function_count() << " functions)\n";
      return kExitOk;
    case OutputMode::DumpMir:
      std::cout << muc::print_mir(front_end.mir_unit, front_end.types, front_end.interner);
      return kExitOk;
    case OutputMode::VerifyMir:
      std::cout << "ok: MIR verified (" << front_end.mir_unit.functions.size() << " functions)\n";
      return kExitOk;
    case OutputMode::DumpLlvm: {
      const muc::CodegenResult result = muc::codegen_llvm(
          front_end.mir_unit, front_end.types, front_end.target, front_end.interner,
          front_end.sources, {});
      if (!result.ok) {
        std::cerr << "muc: internal error: codegen: " << result.error << '\n';
        return kExitFailure;
      }
      std::cout << result.ir;
      return kExitOk;
    }
    case OutputMode::Check: break;
  }

  std::cout << "ok: " << path << " (" << front_end.token_count() << " tokens, "
            << front_end.hir_unit.function_count() << " functions)\n";
  return kExitOk;
}

std::string shell_quote(std::string_view text) {
#ifdef _WIN32
  // cmd.exe quoting is handled by run_command's outer layer on Windows.
  return "\"" + std::string(text) + "\"";
#else
  // POSIX double quotes still expand $(...), backticks, and selected backslashes.
  // Single-quote each argument and encode an embedded apostrophe as '\''.
  std::string quoted = "'";
  for (char ch : text) {
    if (ch == '\'') {
      quoted += "'\\''";
    } else {
      quoted += ch;
    }
  }
  quoted += "'";
  return quoted;
#endif
}

// cmd.exe strips the outer quotes of `cmd /c "<first token>" ...`, so a command whose first
// token is quoted needs one more layer. POSIX sh is fine with the command as built.
int run_command(const std::string& command) {
#ifdef _WIN32
  return std::system(("\"" + command + "\"").c_str());
#else
  return std::system(command.c_str());
#endif
}

std::string host_linker() {
  if (const char* configured = std::getenv("MUC_CC"); configured != nullptr && *configured != '\0') {
    return configured;
  }
  return "gcc";
}

std::string default_output() {
#ifdef _WIN32
  return "a.exe";
#else
  return "a.out";
#endif
}

int build_file(const char* path, const std::string& output, const std::string& cc, bool run,
               const std::map<std::string, std::string>& defines) {
  FrontEnd front_end;
  front_end.defines = defines;
  if (!front_end.run(path)) return kExitFailure;

  const std::string object_path = output + ".o";
  const muc::CodegenResult result = muc::codegen_llvm(
      front_end.mir_unit, front_end.types, front_end.target, front_end.interner,
      front_end.sources, object_path);
  if (!result.ok) {
    std::cerr << "muc: internal error: codegen: " << result.error << '\n';
    return kExitFailure;
  }

  std::string link_command =
      shell_quote(cc) + " " + shell_quote(object_path) + " -o " + shell_quote(output);
  if (front_end.target.os == muc::Os::Linux) link_command += " -lm";
  if (run_command(link_command) != 0) {
    std::cerr << "muc: linking failed: " << link_command << '\n';
    return kExitFailure;
  }
  std::error_code ignored;
  std::filesystem::remove(object_path, ignored);

  std::cout << "ok: " << output << '\n';
  if (!run) return kExitOk;
  std::cout.flush();
  std::filesystem::path executable(output);
  if (!executable.has_parent_path()) executable = std::filesystem::path(".") / executable;
  const int status = run_command(shell_quote(executable.string()));
#ifdef _WIN32
  return status < 0 ? kExitFailure : status;
#else
  if (status == -1) return kExitFailure;
  if (WIFEXITED(status)) return WEXITSTATUS(status);
  if (WIFSIGNALED(status)) return 128 + WTERMSIG(status);
  return kExitFailure;
#endif
}

int run_build(const std::vector<std::string>& args,
              const std::map<std::string, std::string>& defines) {
  std::string path;
  std::string output;
  std::string cc;
  bool run = false;
  for (std::size_t i = 2; i < args.size(); ++i) {
    const std::string_view argument = args[i];
    if (argument == "-o" || argument == "--cc") {
      if (i + 1 >= args.size()) {
        std::cerr << "muc: " << argument << " requires a value\n";
        return kExitUsage;
      }
      if (argument == "-o") {
        output = args[++i];
      } else {
        cc = args[++i];
      }
    } else if (argument == "--run") {
      run = true;
    } else if (!argument.empty() && argument.front() == '-') {
      std::cerr << "muc: unknown build option '" << argument << "'\n";
      return kExitUsage;
    } else if (path.empty()) {
      path = args[i];
    } else {
      std::cerr << "muc: build accepts one source file\n";
      return kExitUsage;
    }
  }
  if (path.empty()) {
    std::cerr << "muc: build requires a source file\n" << kUsage;
    return kExitUsage;
  }
  if (output.empty()) output = default_output();
  if (cc.empty()) cc = host_linker();
  return build_file(path.c_str(), output, cc, run, defines);
}

bool valid_define_name(std::string_view name) {
  if (name.empty()) return false;
  const auto first = static_cast<unsigned char>(name[0]);
  if (!(first == '_' || (first >= 'a' && first <= 'z') || (first >= 'A' && first <= 'Z'))) {
    return false;
  }
  for (char ch : name.substr(1)) {
    const auto byte = static_cast<unsigned char>(ch);
    if (!(byte == '_' || byte == '.' || byte == '-' || (byte >= 'a' && byte <= 'z') ||
          (byte >= 'A' && byte <= 'Z') || (byte >= '0' && byte <= '9'))) {
      return false;
    }
  }
  return true;
}

bool parse_nesting_limit(std::string_view text, std::uint32_t& out) {
  if (text.empty()) return false;
  std::uint32_t value = 0;
  for (char ch : text) {
    if (ch < '0' || ch > '9') return false;
    const std::uint32_t digit = static_cast<std::uint32_t>(ch - '0');
    if (value > (kMaxNestingLimit - digit) / 10) return false;
    value = value * 10 + digit;
  }
  if (value == 0 || value > kMaxNestingLimit) return false;
  out = value;
  return true;
}

bool reserved_define_name(std::string_view name) {
  static constexpr std::string_view kReserved[] = {
      "target_os", "target_arch", "target_abi",   "target_pointer_bits",
      "target_endianness", "is_debug_build", "is_single_threaded"};
  for (std::string_view reserved : kReserved) {
    if (name == reserved) return true;
  }
  return false;
}

int dump_config(const std::map<std::string, std::string>& defines) {
  const TargetInfo target = muc::host_target();
  const muc::BuildConfig build = selected_build_config();
  std::cout << "target_os = TargetOS." << muc::target_os_member(target.os) << '\n'
            << "target_arch = TargetArch." << muc::target_arch_member(target.arch) << '\n'
            << "target_abi = TargetABI." << muc::target_abi_member(target.abi) << '\n'
            << "target_pointer_bits = " << target.pointer_bits << '\n'
            << "target_endianness = Endianness." << muc::endianness_member(target.endianness)
            << '\n'
            << "is_debug_build = " << (build.mode == muc::BuildMode::Debug ? "true" : "false")
            << '\n'
            << "is_single_threaded = " << (build.single_thread ? "true" : "false") << '\n';
  for (const auto& [name, value] : defines) {
    std::cout << "define." << name << " = \"" << escape_for_dump(value) << "\"\n";
  }
  return kExitOk;
}

int run(int argc, char** argv) {
  std::map<std::string, std::string> defines;
  std::vector<std::string> args;
  args.push_back(argc > 0 ? argv[0] : "muc");
  for (int i = 1; i < argc; ++i) {
    const std::string_view argument = argv[i];
    if (argument == "-I") {
      if (i + 1 >= argc) {
        std::cerr << "muc: -I requires a directory" << '\n';
        return kExitUsage;
      }
      g_include_roots.emplace_back(argv[++i]);
      continue;
    }
    if (argument.size() > 2 && argument.substr(0, 2) == "-I") {
      g_include_roots.emplace_back(std::string(argument.substr(2)));
      continue;
    }
    if (argument == "--define") {
      if (i + 1 >= argc) {
        std::cerr << "muc: --define requires NAME[=VALUE]\n";
        return kExitUsage;
      }
      const std::string spec = argv[++i];
      std::string name = spec;
      std::string value = "1";
      if (const auto equals = spec.find('='); equals != std::string::npos) {
        name = spec.substr(0, equals);
        value = spec.substr(equals + 1);
      }
      if (!valid_define_name(name)) {
        std::cerr << "muc: invalid define name '" << name << "'\n";
        return kExitUsage;
      }
      if (reserved_define_name(name)) {
        std::cerr << "muc: cannot redefine reserved constant '" << name << "'\n";
        return kExitUsage;
      }
      if (defines.contains(name)) {
        std::cerr << "muc: duplicate define '" << name << "'\n";
        return kExitUsage;
      }
      if (value.find('\n') != std::string::npos) {
        std::cerr << "muc: define values may not contain newlines\n";
        return kExitUsage;
      }
      defines.emplace(name, value);
      continue;
    }
    std::string_view nesting_value;
    bool has_nesting_option = false;
    if (argument.rfind("--max-nesting=", 0) == 0) {
      nesting_value = std::string_view(argument).substr(14);
      has_nesting_option = true;
    } else if (argument == "--max-nesting") {
      has_nesting_option = true;
      if (i + 1 >= argc) {
        std::cerr << "muc: --max-nesting requires an integer in 1.." << kMaxNestingLimit
                  << "\n";
        return kExitUsage;
      }
      nesting_value = argv[++i];
    }
    if (has_nesting_option) {
      if (!parse_nesting_limit(nesting_value, g_max_nesting)) {
        std::cerr << "muc: --max-nesting requires an integer in 1.." << kMaxNestingLimit
                  << "\n";
        return kExitUsage;
      }
      continue;
    }
    if (argument == "--debug") {
      g_build_config = muc::BuildConfig::debug();
      continue;
    }
    if (argument == "--release") {
      g_build_config = muc::BuildConfig::release();
      continue;
    }
    if (argument == "-g") {
      g_debug_info_requested = true;
      continue;
    }
    if (argument == "--single-thread") {
      g_single_thread = true;
      continue;
    }
    args.push_back(argv[i]);
  }

  if (args.size() < 2) {
    std::cerr << kUsage;
    return kExitUsage;
  }

  const std::string_view command = args[1];
  if (command == "--version") {
    std::cout << "muc " << muc::kVersion << " (build " << muc::kBuild << ")\n";
    return kExitOk;
  }
  if (command == "--help" || command == "-h") {
    std::cout << kUsage;
    return kExitOk;
  }
  if (command == "--list-targets") {
    for (const TargetInfo& target : muc::supported_targets()) {
      std::cout << target.triple << '\n';
    }
    return kExitOk;
  }
  if (command == "--dump-config") return dump_config(defines);
  if (command == "--dump-target") {
    muc::SourceManager sources;
    muc::DiagnosticSink diag;
    if (args.size() > 2) {
      Result<TargetInfo, TargetErrorInfo> parsed = muc::parse_target(args[2]);
      if (!parsed) {
        report_target_error(diag, parsed.error());
        std::cerr << diag.render_text(sources);
        return kExitFailure;
      }
      std::cout << parsed.value().describe();
    } else {
      std::cout << muc::host_target().describe();
    }
    return kExitOk;
  }

  if (command == "--dump-tokens") {
    if (args.size() < 3) {
      std::cerr << "muc: " << command << " requires a file path\n" << kUsage;
      return kExitUsage;
    }
    return dump_tokens(args[2].c_str());
  }
  if (command == "build") return run_build(args, defines);

  if (command == "--check" || command == "--dump-hir" || command == "--verify-hir" ||
      command == "--dump-mir" || command == "--verify-mir" || command == "--dump-llvm") {
    if (args.size() < 3) {
      std::cerr << "muc: " << command << " requires a file path\n" << kUsage;
      return kExitUsage;
    }
    OutputMode mode = OutputMode::Check;
    if (command == "--dump-hir") {
      mode = OutputMode::DumpHir;
    } else if (command == "--verify-hir") {
      mode = OutputMode::VerifyHir;
    } else if (command == "--dump-mir") {
      mode = OutputMode::DumpMir;
    } else if (command == "--verify-mir") {
      mode = OutputMode::VerifyMir;
    } else if (command == "--dump-llvm") {
      mode = OutputMode::DumpLlvm;
    }
    return run_front_end(args[2].c_str(), mode, defines);
  }

  std::cerr << "muc: unknown command '" << command << "'\n" << kUsage;
  return kExitUsage;
}

}  // namespace

int main(int argc, char** argv) {
  try {
    return run(argc, argv);
  } catch (const std::exception& error) {
    std::cerr << "muc: internal error: " << error.what() << '\n';
    return kExitFailure;
  }
}
