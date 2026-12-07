// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 Zhang Guolong

// owns:      the unit loader
// not:       see load/unit_loader.hpp
// pass:      load
// concept:   units

#include "load/unit_loader.hpp"

#include <limits>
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

// Unit names named by `use` declarations; scanned before directive splicing so their exported
// constants are available to this file's conditions.
std::vector<std::string> scan_use_names(const TokenStream& tokens,
                                        const SourceManager& sources) {
  std::vector<std::string> names;
  for (std::size_t i = 0; i < tokens.tokens.size(); ++i) {
    if (tokens.tokens[i].kind != TokenKind::KwUse) continue;
    ++i;
    while (i < tokens.tokens.size()) {
      if (tokens.tokens[i].kind != TokenKind::Identifier) {
        if (tokens.tokens[i].kind == TokenKind::Semicolon) break;
        ++i;
        continue;
      }
      std::string name(sources.text(tokens.tokens[i].span));
      ++i;
      while (i + 1 < tokens.tokens.size() &&
             tokens.tokens[i].kind == TokenKind::Dot &&
             tokens.tokens[i + 1].kind == TokenKind::Identifier) {
        name += ".";
        name += sources.text(tokens.tokens[i + 1].span);
        i += 2;
      }
      names.push_back(std::move(name));
      while (i < tokens.tokens.size() && tokens.tokens[i].kind != TokenKind::Comma &&
             tokens.tokens[i].kind != TokenKind::Semicolon) {
        ++i;
      }
      if (i < tokens.tokens.size() && tokens.tokens[i].kind == TokenKind::Comma) {
        ++i;
        continue;
      }
      break;
    }
  }
  return names;
}

class Loader {
 public:
  Loader(const std::filesystem::path& entry, SourceManager& sources, StringInterner& interner,
         const TargetInfo& target, const BuildConfig& build,
         const std::map<std::string, std::string>& defines, DiagnosticSink& diag,
         const std::vector<std::filesystem::path>& roots, std::uint32_t max_nesting)
      : sources_(sources),
        interner_(interner),
        target_(target),
        build_(build),
        defines_(defines),
        diag_(diag),
        entry_dir_(std::filesystem::absolute(entry).parent_path()),
        roots_(roots),
        max_nesting_(max_nesting) {}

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

  [[nodiscard]] std::optional<std::filesystem::path> resolve_use(
      const std::string& use, const std::filesystem::path& from_dir) const {
    std::error_code ec;
    const std::filesystem::path relative = use_to_relative_path(use);
    std::filesystem::path candidate = from_dir / relative;
    if (std::filesystem::exists(candidate, ec)) return candidate;
    candidate = entry_dir_ / relative;
    if (std::filesystem::exists(candidate, ec)) return candidate;
    for (const std::filesystem::path& root : roots_) {
      const std::filesystem::path rooted = root / relative;
      if (std::filesystem::exists(rooted, ec)) return rooted;
    }
    return std::nullopt;
  }

  // Top-level type names of a loaded unit, used by the parser to disambiguate declarations.
  void collect_type_names(const ast::Program& program, std::vector<std::string>& out) const {
    const auto add = [&](InternedString name) {
      if (name.valid()) out.emplace_back(interner_.view(name));
    };
    for (const ast::StructDecl* declaration : program.structs) {
      if (declaration != nullptr) add(declaration->name);
    }
    for (const ast::EnumDecl* declaration : program.enums) {
      if (declaration != nullptr) add(declaration->name);
    }
    for (const ast::UnionDecl* declaration : program.unions) {
      if (declaration != nullptr) add(declaration->name);
    }
    for (const ast::VariantDecl* declaration : program.variants) {
      if (declaration != nullptr) add(declaration->name);
    }
    for (const ast::InterfaceDecl* declaration : program.interfaces) {
      if (declaration != nullptr) add(declaration->name);
    }
    for (const ast::TypeAliasDecl* declaration : program.type_aliases) {
      if (declaration != nullptr) add(declaration->name);
    }
  }

  // Evaluates the simple integer/bool initializers a library exports to `#if` conditions.
  [[nodiscard]] UnitConstTable collect_unit_consts(const ast::Program& program) {
    UnitConstTable table;
    const auto type_shape = [&](const ast::TypeExpr* type, UnitConstValue& value) {
      if (type == nullptr || type->kind != ast::NodeKind::NamedType) return;
      const std::string_view name =
          interner_.view(static_cast<const ast::NamedType&>(*type).name);
      if (name == "bool") {
        value.is_bool = true;
      } else if (name == "int") {
        value.bits = 32;
      } else if (name == "uint") {
        value.bits = 32;
        value.is_unsigned = true;
      } else if (name == "short") {
        value.bits = 16;
      } else if (name == "ushort") {
        value.bits = 16;
        value.is_unsigned = true;
      } else if (name == "byte") {
        value.bits = 8;
        value.is_unsigned = true;
      } else if (name == "char") {
        value.bits = 8;
      } else if (name == "usize") {
        value.bits = 64;
        value.is_unsigned = true;
      }
    };
    const auto eval = [&](const auto& self,
                          const ast::Expr& expr) -> std::optional<UnitConstValue> {
      using namespace ast;
      if (expr.kind == NodeKind::IntLiteral) {
        UnitConstValue value;
        value.integer = static_cast<std::int64_t>(
            static_cast<const IntLiteral&>(expr).value);
        return value;
      }
      if (expr.kind == NodeKind::BoolLiteral) {
        UnitConstValue value;
        value.is_bool = true;
        value.boolean = static_cast<const BoolLiteral&>(expr).value;
        return value;
      }
      if (expr.kind == NodeKind::Paren) {
        return self(self, *static_cast<const ParenExpr&>(expr).inner);
      }
      if (expr.kind == NodeKind::Identifier) {
        const auto& identifier = static_cast<const IdentifierExpr&>(expr);
        const auto found = table.find(std::string(interner_.view(identifier.name)));
        if (found != table.end()) return found->second;
        return std::nullopt;
      }
      if (expr.kind == NodeKind::Unary) {
        const auto& unary = static_cast<const UnaryExpr&>(expr);
        const auto operand = self(self, *unary.operand);
        if (!operand.has_value()) return std::nullopt;
        UnitConstValue value = *operand;
        if (unary.op == UnaryOp::LogicalNot) {
          if (!value.is_bool) return std::nullopt;
          value.boolean = !value.boolean;
        } else if (value.is_bool) {
          return std::nullopt;
        } else if (unary.op == UnaryOp::Negate) {
          if (value.integer == std::numeric_limits<std::int64_t>::min()) {
            return std::nullopt;
          }
          value.integer = -value.integer;
        } else if (unary.op == UnaryOp::BitNot) {
          value.integer = ~value.integer;
        } else if (unary.op == UnaryOp::Positive) {
          // Unary plus is numeric-only; bool constants are not integer literals.
          return std::nullopt;
        }
        return value;
      }
      if (expr.kind == NodeKind::Binary) {
        const auto& binary = static_cast<const BinaryExpr&>(expr);
        const auto lhs = self(self, *binary.lhs);
        const auto rhs = self(self, *binary.rhs);
        if (!lhs.has_value() || !rhs.has_value()) return std::nullopt;
        UnitConstValue value;
        switch (binary.op) {
          case BinaryOp::LogicalAnd:
          case BinaryOp::LogicalOr:
            if (!lhs->is_bool || !rhs->is_bool) return std::nullopt;
            value.is_bool = true;
            value.boolean = binary.op == BinaryOp::LogicalAnd
                                ? lhs->boolean && rhs->boolean
                                : lhs->boolean || rhs->boolean;
            break;
          case BinaryOp::Add:
          case BinaryOp::Subtract:
          case BinaryOp::Multiply:
          case BinaryOp::Divide:
          case BinaryOp::Remainder:
          case BinaryOp::ShiftLeft:
          case BinaryOp::ShiftRight:
          case BinaryOp::BitAnd:
          case BinaryOp::BitOr:
          case BinaryOp::BitXor:
            if (lhs->is_bool || rhs->is_bool) return std::nullopt;
            break;
          default: break;
        }
        switch (binary.op) {
          case BinaryOp::LogicalAnd:
          case BinaryOp::LogicalOr:
            break;
          case BinaryOp::Add:
            if (__builtin_add_overflow(lhs->integer, rhs->integer, &value.integer)) {
              return std::nullopt;
            }
            break;
          case BinaryOp::Subtract:
            if (__builtin_sub_overflow(lhs->integer, rhs->integer, &value.integer)) {
              return std::nullopt;
            }
            break;
          case BinaryOp::Multiply:
            if (__builtin_mul_overflow(lhs->integer, rhs->integer, &value.integer)) {
              return std::nullopt;
            }
            break;
          case BinaryOp::Divide:
            if (rhs->integer == 0) return std::nullopt;
            if (lhs->integer == std::numeric_limits<std::int64_t>::min() &&
                rhs->integer == -1) {
              return std::nullopt;
            }
            value.integer = lhs->integer / rhs->integer;
            break;
          case BinaryOp::Remainder:
            if (rhs->integer == 0) return std::nullopt;
            if (lhs->integer == std::numeric_limits<std::int64_t>::min() &&
                rhs->integer == -1) {
              return std::nullopt;
            }
            value.integer = lhs->integer % rhs->integer;
            break;
          case BinaryOp::ShiftLeft:
            if (rhs->integer < 0 || rhs->integer >= 64) return std::nullopt;
            value.integer = static_cast<std::int64_t>(
                static_cast<std::uint64_t>(lhs->integer)
                << static_cast<unsigned>(rhs->integer));
            break;
          case BinaryOp::ShiftRight:
            if (rhs->integer < 0 || rhs->integer >= 64) return std::nullopt;
            value.integer = lhs->integer >> rhs->integer;
            break;
          case BinaryOp::BitAnd: value.integer = lhs->integer & rhs->integer; break;
          case BinaryOp::BitOr: value.integer = lhs->integer | rhs->integer; break;
          case BinaryOp::BitXor: value.integer = lhs->integer ^ rhs->integer; break;
          case BinaryOp::Equal:
          case BinaryOp::NotEqual:
            if (lhs->is_bool != rhs->is_bool) return std::nullopt;
            value.is_bool = true;
            value.boolean = lhs->is_bool
                                ? (binary.op == BinaryOp::Equal
                                       ? lhs->boolean == rhs->boolean
                                       : lhs->boolean != rhs->boolean)
                                : (binary.op == BinaryOp::Equal
                                       ? lhs->integer == rhs->integer
                                       : lhs->integer != rhs->integer);
            break;
          case BinaryOp::Less:
          case BinaryOp::LessEqual:
          case BinaryOp::Greater:
          case BinaryOp::GreaterEqual:
            if (lhs->is_bool || rhs->is_bool) return std::nullopt;
            value.is_bool = true;
            if (binary.op == BinaryOp::Less) value.boolean = lhs->integer < rhs->integer;
            if (binary.op == BinaryOp::LessEqual) value.boolean = lhs->integer <= rhs->integer;
            if (binary.op == BinaryOp::Greater) value.boolean = lhs->integer > rhs->integer;
            if (binary.op == BinaryOp::GreaterEqual) value.boolean = lhs->integer >= rhs->integer;
            break;
          default: return std::nullopt;
        }
        return value;
      }
      return std::nullopt;
    };
    std::vector<std::string> exported;
    for (const ast::GlobalConstDecl* declaration : program.global_consts) {
      if (declaration->init == nullptr) continue;
      UnitConstValue shape;
      type_shape(declaration->type, shape);
      const auto evaluated = eval(eval, *declaration->init);
      if (!evaluated.has_value()) continue;
      UnitConstValue value = *evaluated;
      if (shape.is_bool) {
        value.is_bool = true;
      } else if (!value.is_bool) {
        value.bits = shape.bits;
        value.is_unsigned = shape.is_unsigned;
      }
      const std::string name(interner_.view(declaration->name));
      table[name] = value;
      if (declaration->visibility == ast::Visibility::Public) {
        exported.push_back(name);
      }
    }
    UnitConstTable result;
    for (const std::string& name : exported) result[name] = table[name];
    return result;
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
    const std::vector<std::string> scanned_uses = scan_use_names(tokens, sources_);
    active_.insert(key);
    struct ActiveKeyGuard {
      std::unordered_set<std::string>& set;
      std::string key;
      ~ActiveKeyGuard() { set.erase(key); }
    } active_key_guard{active_, key};

    // Load used units before splicing so their public constants can drive this file's `#if`.
    // Conditions only see a unit's constants after its `use` line (handled by the splicer).
    const std::filesystem::path from_dir = std::filesystem::absolute(path).parent_path();
    UnitConstMap unit_consts;
    std::vector<std::string> imported_types;
    for (const std::string& use : scanned_uses) {
      if (use == "std.comptime") continue;
      const auto resolved = resolve_use(use, from_dir);
      if (!resolved.has_value()) continue;
      if (const auto index = load(*resolved, false); index.has_value()) {
        unit_consts[use] = collect_unit_consts(units_[*index].program);
        collect_type_names(units_[*index].program, imported_types);
      }
    }
    tokens = splice_directives(tokens, sources_, target_, build_, defines_, unit_consts, diag_);
    Parser parser(tokens, sources_, interner_, diag_, max_nesting_, imported_types);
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

    bool deps_ok = true;
    std::vector<std::size_t> used_units;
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
  std::uint32_t max_nesting_ = 256;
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
                       const std::vector<std::filesystem::path>& roots,
                       std::uint32_t max_nesting) {
  return Loader(entry, sources, interner, target, build, defines, diag, roots, max_nesting)
      .run(entry);
}

}  // namespace muc
