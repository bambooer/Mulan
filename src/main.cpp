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

#include "config/target_info.hpp"
#include "config/version.hpp"
#include "diag/diagnostic.hpp"
#include "diag/diagnostic_sink.hpp"
#include "source/source_manager.hpp"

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
