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
#include <string>
#include <string_view>

#include "base/string_interner.hpp"
#include "codegen/llvm_codegen.hpp"
#include "config/target_info.hpp"
#include "config/version.hpp"
#include "diag/diagnostic.hpp"
#include "diag/diagnostic_sink.hpp"
#include "hir/hir_builder.hpp"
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
    "  build FILE [-o OUT] [--run] [--cc C]\n"
    "                         compile and link FILE into an executable\n"
    "  --help                  print this help\n";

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
struct FrontEnd {
  muc::SourceManager sources;
  muc::DiagnosticSink diag;
  muc::StringInterner interner;
  muc::TargetInfo target;
  muc::TypeTable types;
  muc::BuildConfig build;
  muc::TokenStream tokens;
  muc::ast::Program program;
  muc::hir::HirUnit hir_unit;
  muc::mir::MirUnit mir_unit;

  FrontEnd() : target(muc::host_target()), types(target) {}

  [[nodiscard]] std::size_t token_count() const {
    return tokens.tokens.empty() ? 0 : tokens.tokens.size() - 1;
  }

  bool run(const char* path) {
    muc::FileId file;
    if (!load_source(path, sources, diag, file)) return false;

    tokens = muc::Lexer(sources, file, diag).tokenize();
    tokens = muc::splice_directives(tokens, sources, target, build, diag);
    if (report_user_errors()) return false;
    muc::Parser parser(tokens, sources, interner, diag);
    program = parser.parse_program();
    if (report_user_errors()) return false;

    muc::HirBuilder builder(program, sources, interner, types, diag);
    hir_unit = builder.build();
    if (report_user_errors()) return false;
    if (const auto error = muc::verify_hir(hir_unit, types)) {
      return report_internal("HIR verifier", *error);
    }

    mir_unit = muc::MirLowering(hir_unit, types).lower();
    if (const auto error = muc::verify_mir(mir_unit, types)) {
      if (std::getenv("MUC_DUMP_ON_FAIL") != nullptr) {
        std::cerr << muc::print_mir(mir_unit, types, interner);
      }
      return report_internal("MIR verifier", *error);
    }
    return true;
  }

  bool report_user_errors() {
    if (!diag.has_errors()) return false;
    std::cerr << diag.render_text(sources);
    return true;
  }

  static bool report_internal(const char* phase, const std::string& message) {
    std::cerr << "muc: internal error: " << phase << ": " << message << '\n';
    return false;
  }
};

enum class OutputMode { Check, DumpHir, VerifyHir, DumpMir, VerifyMir, DumpLlvm };

int run_front_end(const char* path, OutputMode mode) {
  FrontEnd front_end;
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
          front_end.mir_unit, front_end.types, front_end.target, front_end.interner, {});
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

std::string shell_quote(std::string_view text) { return "\"" + std::string(text) + "\""; }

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

int build_file(const char* path, const std::string& output, const std::string& cc, bool run) {
  FrontEnd front_end;
  if (!front_end.run(path)) return kExitFailure;

  const std::string object_path = output + ".o";
  const muc::CodegenResult result = muc::codegen_llvm(front_end.mir_unit, front_end.types,
                                                      front_end.target, front_end.interner,
                                                      object_path);
  if (!result.ok) {
    std::cerr << "muc: internal error: codegen: " << result.error << '\n';
    return kExitFailure;
  }

  const std::string link_command =
      shell_quote(cc) + " " + shell_quote(object_path) + " -o " + shell_quote(output);
  if (run_command(link_command) != 0) {
    std::cerr << "muc: linking failed: " << link_command << '\n';
    return kExitFailure;
  }
  std::error_code ignored;
  std::filesystem::remove(object_path, ignored);

  std::cout << "ok: " << output << '\n';
  if (!run) return kExitOk;
  const int status = run_command(shell_quote(output));
  if (status == 0) return kExitOk;
  // Propagate the program's own exit code so scripts and tests can observe it.
  return status > 0 && status < 256 ? status : kExitFailure;
}

int run_build(int argc, char** argv) {
  std::string path;
  std::string output;
  std::string cc;
  bool run = false;
  for (int i = 2; i < argc; ++i) {
    const std::string_view argument = argv[i];
    if (argument == "-o" || argument == "--cc") {
      if (i + 1 >= argc) {
        std::cerr << "muc: " << argument << " requires a value\n";
        return kExitUsage;
      }
      if (argument == "-o") {
        output = argv[++i];
      } else {
        cc = argv[++i];
      }
    } else if (argument == "--run") {
      run = true;
    } else if (!argument.empty() && argument.front() == '-') {
      std::cerr << "muc: unknown build option '" << argument << "'\n";
      return kExitUsage;
    } else if (path.empty()) {
      path = argv[i];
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
  return build_file(path.c_str(), output, cc, run);
}

int run(int argc, char** argv) {
  if (argc < 2) {
    std::cerr << kUsage;
    return kExitUsage;
  }

  const std::string_view command = argv[1];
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
  if (command == "--dump-target") {
    muc::SourceManager sources;
    muc::DiagnosticSink diag;
    if (argc > 2) {
      Result<TargetInfo, TargetErrorInfo> parsed = muc::parse_target(argv[2]);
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
    if (argc < 3) {
      std::cerr << "muc: " << command << " requires a file path\n" << kUsage;
      return kExitUsage;
    }
    return dump_tokens(argv[2]);
  }
  if (command == "build") return run_build(argc, argv);

  if (command == "--check" || command == "--dump-hir" || command == "--verify-hir" ||
      command == "--dump-mir" || command == "--verify-mir" || command == "--dump-llvm") {
    if (argc < 3) {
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
    return run_front_end(argv[2], mode);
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
