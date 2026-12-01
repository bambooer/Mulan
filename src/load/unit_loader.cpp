// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 Zhang Guolong

// owns:      the unit loader
// not:       see load/unit_loader.hpp
// pass:      load
// concept:   units

#include "load/unit_loader.hpp"

#include <optional>
#include <unordered_map>
#include <unordered_set>
#include <utility>

#include "base/string_interner.hpp"
#include "source/directive.hpp"
#include "syntax/lex/lexer.hpp"
#include "syntax/parse/parser.hpp"

namespace muc {
namespace {

std::string canonical_key(const std::filesystem::path& path) {
  std::error_code ec;
  const auto canonical = std::filesystem::weakly_canonical(path, ec);
  return ec ? path.lexically_normal().string() : canonical.string();
}

std::filesystem::path use_to_relative_path(const std::string& name) {
  std::filesystem::path relative;
  std::string segment;
  for (char ch : name) {
    if (ch == '.') {
      relative /= segment;
      segment.clear();
    } else {
      segment.push_back(ch);
    }
  }
  relative /= segment;
  relative += ".mu";
  return relative;
}

class Loader {
 public:
  Loader(const std::filesystem::path& entry, SourceManager& sources, StringInterner& interner,
         const TargetInfo& target, const BuildConfig& build,
         const std::map<std::string, std::string>& defines, DiagnosticSink& diag,
         const std::vector<std::filesystem::path>& roots)
      : sources_(sources),
        interner_(interner),
        target_(target),
        build_(build),
        defines_(defines),
        diag_(diag),
        entry_dir_(std::filesystem::absolute(entry).parent_path()),
        roots_(roots) {}

  LoadedUnits run(const std::filesystem::path& entry) {
    LoadedUnits result;
    const auto index = load(entry, true);
    result.units = std::move(units_);
    result.entry_token_count = entry_token_count_;
    if (index.has_value()) {
      result.entry_index = *index;
      result.ok = true;
    }
    return result;
  }

 private:
  void report(Span span, std::string message) {
    Diagnostic diagnostic = make_diagnostic(DiagId::DirectiveError, std::move(message));
    diagnostic.primary = span;
    diag_.report(std::move(diagnostic));
  }

  std::optional<std::size_t> load(const std::filesystem::path& path, bool entry) {
    const std::string key = canonical_key(path);
    if (const auto found = done_.find(key); found != done_.end()) return found->second;
    if (active_.contains(key)) {
      report(Span{}, "cyclic 'use' involving '" + path.string() + "'");
      return std::nullopt;
    }

    auto loaded = sources_.load_file(path);
    if (!loaded) {
      Diagnostic diagnostic = make_diagnostic(
          loaded.error().kind == LoadErrorKind::NotFound ? DiagId::SourceNotFound
                                                         : DiagId::SourceIo,
          loaded.error().message);
      diag_.report(std::move(diagnostic));
      return std::nullopt;
    }
    const FileId file = loaded.value();

    TokenStream tokens = Lexer(sources_, file, diag_).tokenize();
    tokens = splice_directives(tokens, sources_, target_, build_, defines_, diag_);
    Parser parser(tokens, sources_, interner_, diag_);
    ast::Program program = parser.parse_program();
    if (diag_.has_errors()) return std::nullopt;
    if (entry) entry_token_count_ = tokens.tokens.empty() ? 0 : tokens.tokens.size() - 1;

    // The canonical full name is the path below the search root; an explicit header name
    // only has to match the file stem (S15.3.R01.3). It is needed before resolving the unit
    // gates of `use` dependencies.
    std::error_code relative_ec;
    std::filesystem::path name_path =
        std::filesystem::relative(path, entry_dir_, relative_ec);
    for (const std::filesystem::path& root : roots_) {
      if (const auto below = std::filesystem::relative(path, root, relative_ec);
          !relative_ec && !below.empty() && below.string().rfind("..", 0) != 0) {
        name_path = below;
        break;
      }
    }
    std::string full_name;
    {
      std::string stem;
      for (const auto& segment : name_path) {
        const std::string part = segment.string();
        if (part.empty()) continue;
        if (!full_name.empty()) full_name += ".";
        const std::string without_ext =
            part.ends_with(".mu") ? part.substr(0, part.size() - 3) : part;
        full_name += without_ext;
        stem = without_ext;
      }
      if (!program.unit_name.empty() && program.unit_name != stem) {
        diag_.report(make_diagnostic(
            DiagId::DirectiveError,
            "unit name '" + program.unit_name + "' does not match file stem '" + stem + "'"));
      }
      program.unit_name = full_name;
    }
    const auto library_of = [](const std::string& unit_name) {
      return unit_library(unit_name);
    };

    active_.insert(key);
    bool deps_ok = true;
    std::vector<std::size_t> used_units;
    const std::filesystem::path from_dir = std::filesystem::absolute(path).parent_path();
    for (const std::string& use : program.uses) {
      // Toolchain-provided units have no source file in the user's tree.
      if (use == "std.comptime") continue;
      const std::filesystem::path relative = use_to_relative_path(use);
      std::filesystem::path candidate = from_dir / relative;
      std::error_code ec;
      if (!std::filesystem::exists(candidate, ec)) {
        const std::filesystem::path alternative = entry_dir_ / relative;
        if (std::filesystem::exists(alternative, ec)) {
          candidate = alternative;
        } else {
          // Search roots: `use a.b` maps to `<root>/a/b.mu` (S15.3.R01.6).
          for (const std::filesystem::path& root : roots_) {
            const std::filesystem::path rooted = root / relative;
            if (std::filesystem::exists(rooted, ec)) {
              candidate = rooted;
              break;
            }
          }
          if (candidate == from_dir / relative) {
            report(sources_.full_span(file), "cannot resolve use '" + use + "'");
            deps_ok = false;
            continue;
          }
        }
      }
      const auto dependency = load(candidate, false);
      if (!dependency.has_value()) {
        deps_ok = false;
        continue;
      }
      // Unit gates (S15.3.R02.3): private units cannot be used; internal units only from
      // the same library.
      const UnitSource& target = units_[*dependency];
      if (target.program.unit_visibility == ast::Visibility::Private) {
        report(sources_.full_span(file), "unit '" + target.unit_name + "' is private");
        deps_ok = false;
        continue;
      }
      if (target.program.unit_visibility == ast::Visibility::Internal &&
          library_of(target.unit_name) != library_of(full_name)) {
        report(sources_.full_span(file),
               "unit '" + target.unit_name + "' is internal to library '" +
                   library_of(target.unit_name) + "'");
        deps_ok = false;
        continue;
      }
      used_units.push_back(*dependency);
    }
    // Qualified references (`a.b.T`, `a.b.f`) load their candidate units without a `use`
    // edge (S15.3.R03.3); a prefix that names no file is not an error.
    for (const std::string& prefix : program.qualified_prefixes) {
      if (prefix.empty()) continue;
      const std::filesystem::path relative = use_to_relative_path(prefix);
      std::filesystem::path candidate = from_dir / relative;
      std::error_code ec;
      if (!std::filesystem::exists(candidate, ec)) {
        candidate = entry_dir_ / relative;
        if (!std::filesystem::exists(candidate, ec)) {
          bool found = false;
          for (const std::filesystem::path& root : roots_) {
            const std::filesystem::path rooted = root / relative;
            if (std::filesystem::exists(rooted, ec)) {
              candidate = rooted;
              found = true;
              break;
            }
          }
          if (!found) continue;
        }
      }
      const auto dependency = load(candidate, false);
      if (!dependency.has_value()) deps_ok = false;
    }
    active_.erase(key);
    if (!deps_ok) return std::nullopt;

    UnitSource unit;
    unit.path = path;
    unit.used_units = std::move(used_units);
    unit.unit_name = full_name;
    unit.program = std::move(program);
    const auto index = units_.size();
    units_.push_back(std::move(unit));
    done_.emplace(key, index);
    return index;
  }

  SourceManager& sources_;
  StringInterner& interner_;
  const TargetInfo& target_;
  const BuildConfig& build_;
  const std::map<std::string, std::string>& defines_;
  DiagnosticSink& diag_;
  std::filesystem::path entry_dir_;
  std::vector<std::filesystem::path> roots_;
  std::vector<UnitSource> units_;
  std::unordered_map<std::string, std::size_t> done_;
  std::unordered_set<std::string> active_;
  std::size_t entry_token_count_ = 0;
};

}  // namespace

std::string unit_library(std::string_view unit_name) {
  const std::size_t dot = unit_name.find('.');
  return std::string(dot == std::string_view::npos ? std::string_view{}
                                                   : unit_name.substr(0, dot));
}

LoadedUnits load_units(const std::filesystem::path& entry, SourceManager& sources,
                       StringInterner& interner, const TargetInfo& target,
                       const BuildConfig& build,
                       const std::map<std::string, std::string>& defines,
                       DiagnosticSink& diag,
                       const std::vector<std::filesystem::path>& roots) {
  return Loader(entry, sources, interner, target, build, defines, diag, roots).run(entry);
}

}  // namespace muc
