// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 Zhang Guolong

// owns:      unit tests for syntax/parse and the AST shape
// not:       semantic analysis
// pass:      tests
// concept:   parsing

#include <string>
#include <string_view>
#include <utility>

#include "base/string_interner.hpp"
#include "diag/diagnostic_sink.hpp"
#include "source/source_manager.hpp"
#include "syntax/ast/ast.hpp"
#include "syntax/lex/lexer.hpp"
#include "syntax/parse/parser.hpp"
#include "test_framework.hpp"

namespace {

struct Parsed {
  muc::SourceManager sources;
  muc::DiagnosticSink diag;
  muc::StringInterner interner;
  muc::FileId file;
  muc::TokenStream tokens;
  muc::ast::Program program;

  explicit Parsed(std::string text) {
    file = sources.add_file("test.mu", std::move(text));
    tokens = muc::Lexer(sources, file, diag).tokenize();
    muc::Parser parser(tokens, sources, interner, diag);
    program = parser.parse_program();
  }

  [[nodiscard]] std::string_view name(muc::InternedString id) const {
    return interner.view(id);
  }

  [[nodiscard]] bool reports(muc::DiagId id) const {
    for (const muc::Diagnostic& diagnostic : diag.diagnostics()) {
      if (diagnostic.id == id) return true;
    }
    return false;
  }
};

const muc::ast::Stmt* statement_at(const muc::ast::BlockStmt* block, std::size_t index) {
  return block->stmts[index];
}

}  // namespace

MU_TEST(parser, empty_program_has_no_functions) {
  Parsed parsed("");
  CHECK(!parsed.diag.has_errors());
  CHECK(parsed.program.functions.empty());
}

MU_TEST(parser, parses_minimal_main) {
  Parsed parsed("int main() { return 0; }\n");
  CHECK(!parsed.diag.has_errors());
  CHECK_EQ(parsed.program.functions.size(), 1u);

  const muc::ast::FuncDecl* main_fn = parsed.program.functions[0];
  CHECK_EQ(parsed.name(main_fn->name), std::string_view("main"));
  CHECK(main_fn->return_type != nullptr);
  CHECK(main_fn->return_type->kind == muc::ast::NodeKind::NamedType);
  const auto* return_type = static_cast<const muc::ast::NamedType*>(main_fn->return_type);
  CHECK(return_type->builtin);
  CHECK_EQ(parsed.name(return_type->name), std::string_view("int"));
  CHECK(main_fn->body != nullptr);
  CHECK_EQ(main_fn->body->stmts.size(), 1u);

  const muc::ast::Stmt* statement = statement_at(main_fn->body, 0);
  CHECK(statement->kind == muc::ast::NodeKind::Return);
  const auto* return_stmt = static_cast<const muc::ast::ReturnStmt*>(statement);
  CHECK(return_stmt->value != nullptr);
  CHECK(return_stmt->value->kind == muc::ast::NodeKind::IntLiteral);
  CHECK_EQ(static_cast<const muc::ast::IntLiteral*>(return_stmt->value)->value, 0u);
}

MU_TEST(parser, parses_params_and_binary_precedence) {
  Parsed parsed("int add(int a, int b) { return a + b * 2; }\n");
  CHECK(!parsed.diag.has_errors());
  const muc::ast::FuncDecl* function = parsed.program.functions[0];
  CHECK_EQ(function->params.size(), 2u);
  CHECK_EQ(parsed.name(function->params[0].name), std::string_view("a"));
  CHECK(function->params[0].mode == muc::ast::ParamMode::Value);

  const auto* return_stmt =
      static_cast<const muc::ast::ReturnStmt*>(statement_at(function->body, 0));
  CHECK(return_stmt->value->kind == muc::ast::NodeKind::Binary);
  const auto* add = static_cast<const muc::ast::BinaryExpr*>(return_stmt->value);
  CHECK(add->op == muc::ast::BinaryOp::Add);
  CHECK(add->rhs->kind == muc::ast::NodeKind::Binary);
  const auto* multiply = static_cast<const muc::ast::BinaryExpr*>(add->rhs);
  CHECK(multiply->op == muc::ast::BinaryOp::Multiply);
}

MU_TEST(parser, parses_conditional_and_unary) {
  Parsed parsed("int main() { return not flag ? -1 : +2; }\n");
  CHECK(!parsed.diag.has_errors());
  const auto* return_stmt = static_cast<const muc::ast::ReturnStmt*>(
      statement_at(parsed.program.functions[0]->body, 0));
  CHECK(return_stmt->value->kind == muc::ast::NodeKind::Conditional);

  const auto* conditional = static_cast<const muc::ast::ConditionalExpr*>(return_stmt->value);
  CHECK(conditional->condition->kind == muc::ast::NodeKind::Unary);
  CHECK(conditional->then_expr->kind == muc::ast::NodeKind::Unary);
  CHECK(conditional->else_expr->kind == muc::ast::NodeKind::Unary);
}

MU_TEST(parser, parses_postfix_chains) {
  Parsed parsed("int main() { return f(a).b[0]; }\n");
  CHECK(!parsed.diag.has_errors());
  const auto* return_stmt = static_cast<const muc::ast::ReturnStmt*>(
      statement_at(parsed.program.functions[0]->body, 0));

  CHECK(return_stmt->value->kind == muc::ast::NodeKind::Index);
  const auto* index = static_cast<const muc::ast::IndexExpr*>(return_stmt->value);
  CHECK(index->base->kind == muc::ast::NodeKind::Field);
  const auto* field = static_cast<const muc::ast::FieldExpr*>(index->base);
  CHECK_EQ(parsed.name(field->field), std::string_view("b"));
  CHECK(field->base->kind == muc::ast::NodeKind::Call);
  const auto* call = static_cast<const muc::ast::CallExpr*>(field->base);
  CHECK_EQ(call->args.size(), 1u);
}

MU_TEST(parser, parses_local_declarations) {
  Parsed parsed("int main() { int x = 1; auto y = x; return y; }\n");
  CHECK(!parsed.diag.has_errors());
  const muc::ast::BlockStmt* body = parsed.program.functions[0]->body;
  CHECK_EQ(body->stmts.size(), 3u);

  CHECK(body->stmts[0]->kind == muc::ast::NodeKind::DeclStmt);
  const auto* x = static_cast<const muc::ast::DeclStmt*>(body->stmts[0]);
  CHECK_EQ(parsed.name(x->name), std::string_view("x"));
  CHECK(!x->is_auto);
  CHECK(x->type != nullptr);
  CHECK(x->init != nullptr);

  const auto* y = static_cast<const muc::ast::DeclStmt*>(body->stmts[1]);
  CHECK(y->is_auto);
  CHECK(y->type == nullptr);

  const auto* ret = static_cast<const muc::ast::ReturnStmt*>(body->stmts[2]);
  CHECK(ret->value->kind == muc::ast::NodeKind::Identifier);
}

MU_TEST(parser, parses_pointer_and_array_types) {
  Parsed parsed("int main() { int* p = null; int[4] a; return 0; }\n");
  CHECK(!parsed.diag.has_errors());
  const muc::ast::BlockStmt* body = parsed.program.functions[0]->body;
  const auto* pointer = static_cast<const muc::ast::DeclStmt*>(body->stmts[0]);
  CHECK(pointer->type->kind == muc::ast::NodeKind::PointerType);

  const auto* array = static_cast<const muc::ast::DeclStmt*>(body->stmts[1]);
  CHECK(array->type->kind == muc::ast::NodeKind::ArrayType);
}

MU_TEST(parser, parses_param_modes_and_ref_return) {
  Parsed parsed("const ref int get(const ref int value) { return value; }\n");
  CHECK(!parsed.diag.has_errors());
  const muc::ast::FuncDecl* function = parsed.program.functions[0];
  CHECK(function->returns_ref);
  CHECK_EQ(function->params.size(), 1u);
  CHECK(function->params[0].mode == muc::ast::ParamMode::ConstRef);
}

MU_TEST(parser, accepts_function_declarations_without_a_body) {
  Parsed parsed("void f();\n");
  CHECK(!parsed.diag.has_errors());
  CHECK_EQ(parsed.program.functions.size(), 1u);
  CHECK(parsed.program.functions[0]->body == nullptr);
}

MU_TEST(parser, reports_missing_semicolon) {
  Parsed parsed("int main() { return 1 }\n");
  CHECK(parsed.reports(muc::DiagId::ParseExpectedToken));
}

MU_TEST(parser, reports_unsupported_top_level_declarations) {
  Parsed parsed("struct Point { int x; };\n");
  CHECK(parsed.reports(muc::DiagId::ParseUnexpectedToken));
}

MU_TEST(parser, reports_unsupported_statements) {
  Parsed parsed("int main() { if (1) { } return 0; }\n");
  CHECK(parsed.reports(muc::DiagId::ParseUnexpectedToken));
}
