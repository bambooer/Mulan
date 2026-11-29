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
#include "source/source_manager.hpp"
#include "syntax/ast/ast.hpp"
#include "syntax/lex/lexer.hpp"
#include "syntax/parse/parser.hpp"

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
    "  --check FILE           lex and parse FILE; report diagnostics\n"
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

int check_file(const char* path) {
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
  const std::size_t token_count = tokens.tokens.empty() ? 0 : tokens.tokens.size() - 1;
  std::cout << "ok: " << path << " (" << token_count << " tokens, " << program.functions.size()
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

  if (command == "--dump-tokens" || command == "--check") {
    if (argc < 3) {
      std::cerr << "muc: " << command << " requires a file path\n" << kUsage;
      return kExitUsage;
    }
    return command == "--dump-tokens" ? dump_tokens(argv[2]) : check_file(argv[2]);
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
