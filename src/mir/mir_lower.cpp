// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 Zhang Guolong

// owns:      MirLowering implementation
// not:       see mir/mir_lower.hpp
// pass:      lower
// concept:   MIR lowering

#include "mir/mir_lower.hpp"

#include <cassert>
#include <stdexcept>
#include <type_traits>
#include <utility>
#include <variant>

namespace muc {
namespace {

mir::Operand void_operand(TypeId type) { return mir::Operand{type, mir::VoidValue{}}; }

}  // namespace

MirLowering::MirLowering(const hir::HirUnit& hir, const TypeTable& types)
    : hir_(hir), types_(types) {}

void MirLowering::internal(const char* message) { throw std::logic_error(message); }

mir::MirUnit MirLowering::lower() {
  mir::MirUnit unit;
  for (std::size_t i = 0; i < hir_.function_count(); ++i) {
    unit.functions.push_back(lower_function(hir_.function(FuncId{static_cast<std::uint32_t>(i)}), i));
  }
  return unit;
}

mir::MirFunction MirLowering::lower_function(const hir::HirFunction& function, std::size_t index) {
  mir::MirFunction lowered;
  lowered.id = FuncId{static_cast<std::uint32_t>(index)};
  lowered.name = function.name;
  lowered.return_type = function.return_type;
  lowered.returns_ref = function.returns_ref;
  lowered.span = function.body.valid() ? hir_.stmt(function.body).span : function.locals.empty()
                                                    ? Span{}
                                                    : function.locals.front().span;
  for (const hir::HirLocal& local : function.locals) {
    lowered.locals.push_back({local.name, local.type, local.is_param, false});
  }
  for (LocalId param : function.params) lowered.params.push_back(MirLocalId{param.value()});

  function_ = &lowered;
  current_block_ = BlockId{};
  if (function.body.valid()) {
    lowered.entry = new_block();
    current_block_ = lowered.entry;
    lower_stmt(hir_.stmt(function.body));

    // A straight-line function may fall off its end; HIR rejects that for non-void functions,
    // and the verifier re-checks the return type, so lowering only needs a terminal here.
    if (current_block_.valid() && !block(current_block_).terminator) {
      set_terminator(mir::ReturnTerminator{});
    }
  }

  function_ = nullptr;
  return lowered;
}

void MirLowering::lower_stmt(const hir::HirStmt& statement) {
  if (!current_block_.valid()) return;  // dead code after a return

  std::visit(
      [&](const auto& data) {
        using T = std::decay_t<decltype(data)>;
        if constexpr (std::is_same_v<T, hir::HirBlock>) {
          for (HirStmtId child : data.stmts) {
            lower_stmt(hir_.stmt(child));
          }
        } else if constexpr (std::is_same_v<T, hir::HirReturn>) {
          mir::ReturnTerminator terminator;
          if (data.value.valid()) {
            terminator.has_value = true;
            terminator.value = lower_expr(data.value);
          }
          set_terminator(std::move(terminator));
          current_block_ = BlockId{};
        } else if constexpr (std::is_same_v<T, hir::HirExprStmt>) {
          (void)lower_expr(data.expr);
        } else if constexpr (std::is_same_v<T, hir::HirLocalDecl>) {
          mir::Operand init = lower_expr(data.init);
          if (std::holds_alternative<mir::VoidValue>(init.value)) {
            internal("local variable initialized with a void value");
          }
          mir::AssignStmt assign;
          assign.place = mir::Place{MirLocalId{data.local.value()}};
          assign.rvalue = std::move(init);
          emit(mir::Stmt{statement.span, std::move(assign)});
        } else if constexpr (std::is_same_v<T, hir::HirAssign>) {
          mir::Operand value = lower_expr(data.value);
          if (std::holds_alternative<mir::VoidValue>(value.value)) {
            internal("assignment of a void value");
          }
          mir::AssignStmt assign;
          assign.place = mir::Place{MirLocalId{data.local.value()}};
          assign.rvalue = std::move(value);
          emit(mir::Stmt{statement.span, std::move(assign)});
        } else if constexpr (std::is_same_v<T, hir::HirIf>) {
          mir::Operand condition = lower_expr(data.condition);
          const BlockId then_block = new_block();
          const bool has_else = data.else_branch.valid();
          const BlockId else_block = has_else ? new_block() : BlockId{};
          const BlockId join_block = new_block();

          mir::BranchTerminator branch;
          branch.condition = std::move(condition);
          branch.then_block = then_block;
          branch.else_block = has_else ? else_block : join_block;
          set_terminator(std::move(branch));

          current_block_ = then_block;
          lower_stmt(hir_.stmt(data.then_branch));
          const bool then_falls = current_block_.valid();
          if (then_falls) set_terminator(mir::GotoTerminator{join_block});

          bool else_falls = true;  // without an `else`, the branch edge reaches the join
          if (has_else) {
            current_block_ = else_block;
            lower_stmt(hir_.stmt(data.else_branch));
            else_falls = current_block_.valid();
            if (else_falls) set_terminator(mir::GotoTerminator{join_block});
          }

          current_block_ = join_block;
          if (!then_falls && has_else && !else_falls) {
            // Every path returned: the join is unreachable and later statements are dead.
            set_terminator(mir::UnreachableTerminator{});
            current_block_ = BlockId{};
          }
        } else if constexpr (std::is_same_v<T, hir::HirWhile>) {
          const BlockId header = new_block();
          const BlockId body = new_block();
          const BlockId exit_block = new_block();
          set_terminator(mir::GotoTerminator{header});

          current_block_ = header;
          mir::Operand condition = lower_expr(data.condition);
          mir::BranchTerminator branch;
          branch.condition = std::move(condition);
          branch.then_block = body;
          branch.else_block = exit_block;
          set_terminator(std::move(branch));

          current_block_ = body;
          loop_stack_.push_back({exit_block, header});
          lower_stmt(hir_.stmt(data.body));
          loop_stack_.pop_back();
          if (current_block_.valid()) set_terminator(mir::GotoTerminator{header});

          current_block_ = exit_block;
        } else if constexpr (std::is_same_v<T, hir::HirFor>) {
          if (data.init.valid()) lower_stmt(hir_.stmt(data.init));

          const BlockId header = new_block();
          const BlockId body = new_block();
          const BlockId step = new_block();
          const BlockId exit_block = new_block();
          set_terminator(mir::GotoTerminator{header});

          current_block_ = header;
          if (data.condition.valid()) {
            mir::Operand condition = lower_expr(data.condition);
            set_terminator(mir::BranchTerminator{std::move(condition), body, exit_block});
          } else {
            set_terminator(mir::GotoTerminator{body});
          }

          current_block_ = body;
          loop_stack_.push_back({exit_block, step});
          lower_stmt(hir_.stmt(data.body));
          loop_stack_.pop_back();
          if (current_block_.valid()) set_terminator(mir::GotoTerminator{step});

          current_block_ = step;
          if (data.step.valid()) lower_stmt(hir_.stmt(data.step));
          if (current_block_.valid()) set_terminator(mir::GotoTerminator{header});

          current_block_ = exit_block;
        } else if constexpr (std::is_same_v<T, hir::HirBreak>) {
          if (loop_stack_.empty()) internal("break outside a loop reached MIR lowering");
          set_terminator(mir::GotoTerminator{loop_stack_.back().break_target});
          current_block_ = BlockId{};
        } else if constexpr (std::is_same_v<T, hir::HirContinue>) {
          if (loop_stack_.empty()) internal("continue outside a loop reached MIR lowering");
          set_terminator(mir::GotoTerminator{loop_stack_.back().continue_target});
          current_block_ = BlockId{};
        }
      },
      statement.data);
}

mir::Operand MirLowering::lower_expr(HirExprId id) {
  const hir::HirExpr& expr = hir_.expr(id);

  return std::visit(
      [&](const auto& data) -> mir::Operand {
        using T = std::decay_t<decltype(data)>;
        if constexpr (std::is_same_v<T, hir::HirError>) {
          internal("error expression reached MIR lowering");
        } else if constexpr (std::is_same_v<T, hir::HirIntLiteral>) {
          return mir::Operand{expr.type, mir::IntConstant{data.value}};
        } else if constexpr (std::is_same_v<T, hir::HirFloatLiteral>) {
          return mir::Operand{expr.type, mir::FloatConstant{data.value}};
        } else if constexpr (std::is_same_v<T, hir::HirCharLiteral>) {
          return mir::Operand{expr.type, mir::CharConstant{data.value}};
        } else if constexpr (std::is_same_v<T, hir::HirBoolLiteral>) {
          return mir::Operand{expr.type, mir::BoolConstant{data.value}};
        } else if constexpr (std::is_same_v<T, hir::HirNullLiteral>) {
          return mir::Operand{expr.type, mir::NullConstant{}};
        } else if constexpr (std::is_same_v<T, hir::HirLocalRef>) {
          return copy_of(MirLocalId{data.local.value()}, expr.type);
        } else if constexpr (std::is_same_v<T, hir::HirUnary>) {
          mir::Operand operand = lower_expr(data.operand);
          const MirLocalId destination = new_temp(expr.type);
          mir::AssignStmt assign;
          assign.place = mir::Place{destination};
          assign.rvalue = mir::UnaryRvalue{data.op, std::move(operand)};
          emit(mir::Stmt{expr.span, std::move(assign)});
          return copy_of(destination, expr.type);
        } else if constexpr (std::is_same_v<T, hir::HirBinary>) {
          if (data.op == BinaryOp::LogicalAnd || data.op == BinaryOp::LogicalOr) {
            mir::Operand lhs = lower_expr(data.lhs);
            const MirLocalId destination = new_temp(expr.type);
            const BlockId rhs_block = new_block();
            const BlockId short_block = new_block();
            const BlockId join_block = new_block();

            mir::BranchTerminator branch;
            branch.condition = std::move(lhs);
            branch.then_block = data.op == BinaryOp::LogicalAnd ? rhs_block : short_block;
            branch.else_block = data.op == BinaryOp::LogicalAnd ? short_block : rhs_block;
            set_terminator(std::move(branch));

            current_block_ = short_block;
            emit(mir::Stmt{expr.span,
                           mir::AssignStmt{mir::Place{destination},
                                           mir::Operand{expr.type,
                                                        mir::BoolConstant{data.op ==
                                                                          BinaryOp::LogicalOr}}}});
            set_terminator(mir::GotoTerminator{join_block});

            current_block_ = rhs_block;
            mir::Operand rhs = lower_expr(data.rhs);
            emit(mir::Stmt{expr.span,
                           mir::AssignStmt{mir::Place{destination}, std::move(rhs)}});
            set_terminator(mir::GotoTerminator{join_block});

            current_block_ = join_block;
            return copy_of(destination, expr.type);
          }

          mir::Operand lhs = lower_expr(data.lhs);
          mir::Operand rhs = lower_expr(data.rhs);
          const MirLocalId destination = new_temp(expr.type);
          mir::AssignStmt assign;
          assign.place = mir::Place{destination};
          assign.rvalue = mir::BinaryRvalue{data.op, std::move(lhs), std::move(rhs)};
          emit(mir::Stmt{expr.span, std::move(assign)});
          return copy_of(destination, expr.type);
        } else if constexpr (std::is_same_v<T, hir::HirConditional>) {
          mir::Operand condition = lower_expr(data.condition);
          const MirLocalId destination = new_temp(expr.type);
          const BlockId then_block = new_block();
          const BlockId else_block = new_block();
          const BlockId join_block = new_block();

          mir::BranchTerminator branch;
          branch.condition = std::move(condition);
          branch.then_block = then_block;
          branch.else_block = else_block;
          set_terminator(std::move(branch));

          current_block_ = then_block;
          mir::Operand then_value = lower_expr(data.then_expr);
          emit(mir::Stmt{expr.span,
                         mir::AssignStmt{mir::Place{destination}, std::move(then_value)}});
          set_terminator(mir::GotoTerminator{join_block});

          current_block_ = else_block;
          mir::Operand else_value = lower_expr(data.else_expr);
          emit(mir::Stmt{expr.span,
                         mir::AssignStmt{mir::Place{destination}, std::move(else_value)}});
          set_terminator(mir::GotoTerminator{join_block});

          current_block_ = join_block;
          return copy_of(destination, expr.type);
        } else if constexpr (std::is_same_v<T, hir::HirCall>) {
          std::vector<mir::Operand> args;
          args.reserve(data.args.size());
          for (HirExprId arg : data.args) args.push_back(lower_expr(arg));

          mir::CallStmt call;
          call.callee = data.callee;
          call.args = std::move(args);
          if (types_.is_void(expr.type)) {
            emit(mir::Stmt{expr.span, std::move(call)});
            return void_operand(expr.type);
          }
          const MirLocalId destination = new_temp(expr.type);
          call.has_destination = true;
          call.destination = mir::Place{destination};
          emit(mir::Stmt{expr.span, std::move(call)});
          return copy_of(destination, expr.type);
        } else if constexpr (std::is_same_v<T, hir::HirConvert>) {
          mir::Operand operand = lower_expr(data.value);
          const MirLocalId destination = new_temp(expr.type);
          mir::AssignStmt assign;
          assign.place = mir::Place{destination};
          assign.rvalue = mir::CastRvalue{std::move(operand), expr.type, false};
          emit(mir::Stmt{expr.span, std::move(assign)});
          return copy_of(destination, expr.type);
        } else if constexpr (std::is_same_v<T, hir::HirCast>) {
          mir::Operand operand = lower_expr(data.value);
          const MirLocalId destination = new_temp(expr.type);
          mir::AssignStmt assign;
          assign.place = mir::Place{destination};
          assign.rvalue = mir::CastRvalue{std::move(operand), expr.type, true};
          emit(mir::Stmt{expr.span, std::move(assign)});
          return copy_of(destination, expr.type);
        } else {
          internal("unhandled HIR expression in MIR lowering");
        }
      },
      expr.data);
}

BlockId MirLowering::new_block() {
  const BlockId id{static_cast<std::uint32_t>(function_->blocks.size())};
  mir::BasicBlock bb;
  bb.id = id;
  bb.span = function_->span;
  function_->blocks.push_back(std::move(bb));
  return id;
}

MirLocalId MirLowering::new_temp(TypeId type) {
  const MirLocalId id{static_cast<std::uint32_t>(function_->locals.size())};
  function_->locals.push_back({InternedString{}, type, false, true});
  return id;
}

mir::BasicBlock& MirLowering::block(BlockId id) { return function_->blocks.at(id.value()); }

mir::Operand MirLowering::copy_of(MirLocalId local, TypeId type) const {
  return mir::Operand{type, mir::Place{local}};
}

void MirLowering::emit(mir::Stmt statement) {
  block(current_block_).stmts.push_back(std::move(statement));
}

void MirLowering::set_terminator(mir::Terminator terminator) {
  mir::BasicBlock& bb = block(current_block_);
  assert(!bb.terminator && "block already has a terminator");
  bb.terminator = std::move(terminator);
}

}  // namespace muc
