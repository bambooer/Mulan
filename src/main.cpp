// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 Zhang Guolong

// owns:      the muc command line, exit codes, and wiring of config/diag into user-visible output
// not:       compiler passes; the driver grows here as the pipeline lands
// pass:      driver
// concept:   driver

#include <exception>
#include <iostream>
#include <string>
#include <string_view>

#include "base/string_interner.hpp"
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

enum class OutputMode { Check, DumpHir, VerifyHir, DumpMir, VerifyMir };

int run_hir(const char* path, OutputMode mode) {
  muc::SourceManager sources;
  muc::DiagnosticSink diag;
  muc::StringInterner interner;
  muc::FileId file;
  if (!load_source(path, sources, diag, file)) return kExitFailure;

  muc::Lexer lexer(sources, file, diag);
  muc::TokenStream tokens = lexer.tokenize();
  muc::Parser parser(tokens, sources, interner, diag);
  muc::ast::Program program = parser.parse_program();
  if (diag.has_errors()) {
    std::cerr << diag.render_text(sources);
    return kExitFailure;
  }

  muc::TargetInfo target = muc::host_target();
  muc::TypeTable types(target);
  muc::HirBuilder builder(program, sources, interner, types, diag);
  muc::hir::HirUnit unit = builder.build();
  if (diag.has_errors()) {
    std::cerr << diag.render_text(sources);
    return kExitFailure;
  }

  if (const auto error = muc::verify_hir(unit, types)) {
    std::cerr << "muc: internal error: HIR verifier: " << *error << '\n';
    return kExitFailure;
  }

  if (mode == OutputMode::DumpHir) {
    std::cout << muc::print_hir(unit, types, interner);
    return kExitOk;
  }
  if (mode == OutputMode::VerifyHir) {
    std::cout << "ok: HIR verified (" << unit.function_count() << " functions)\n";
    return kExitOk;
  }

  muc::MirLowering lowering(unit, types);
  muc::mir::MirUnit mir_unit = lowering.lower();
  if (const auto error = muc::verify_mir(mir_unit, types)) {
    std::cerr << "muc: internal error: MIR verifier: " << *error << '\n';
    return kExitFailure;
  }

  if (mode == OutputMode::DumpMir) {
    std::cout << muc::print_mir(mir_unit, types, interner);
    return kExitOk;
  }
  if (mode == OutputMode::VerifyMir) {
    std::cout << "ok: MIR verified (" << mir_unit.functions.size() << " functions)\n";
    return kExitOk;
  }
  const std::size_t token_count = tokens.tokens.empty() ? 0 : tokens.tokens.size() - 1;
  std::cout << "ok: " << path << " (" << token_count << " tokens, " << unit.function_count()
            << " functions)\n";
  return kExitOk;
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
  if (command == "--check" || command == "--dump-hir" || command == "--verify-hir" ||
      command == "--dump-mir" || command == "--verify-mir") {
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
    }
    return run_hir(argv[2], mode);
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
