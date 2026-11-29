# Mulan

Mulan is a systems programming language that keeps C's low-level power (pointers, manual
memory, the C ABI) and adds modern language facilities on top of it.

This repository is the Mulan compiler. It is being rebuilt around the 0.1 architecture; the
previous compiler (build 307 and earlier) is preserved under `history/phase0/` for reference
only and is not built.

## Status

Walking skeleton with an end-to-end path for a small subset:

```text
int main() {
    int base = 4;
    return base + 1;
}
```

- `src/base` — typed IDs, stable arenas, interning, hashing, `Result`
- `src/config` — `TargetInfo`, `BuildConfig`, `LanguageOptions`, `CompileContext`
- `src/source` — source buffers, spans, line tables
- `src/diag` — stable diagnostic IDs and text/JSON rendering
- `src/syntax` — lexer, source-shaped AST, recursive-descent parser
- `src/types` — builtin/pointer/array types, widths, conversions
- `src/hir` — typed HIR, builder, printer, verifier
- `src/mir` — CFG MIR, lowering, printer, verifier (definite initialization)
- `src/codegen` — LLVM IR and object emission

Supported today: functions, parameters, local declarations, assignment (including compound
operators), `if`/`else if`/`else`, `while`, `return`, integer/float/char/bool literals, unary
and binary operators, compound assignment and `++`/`--`, Python-style conditionals (`a if cond else b`), short-circuit
`and`/`or`, direct calls, implicit numeric widening,
explicit `as` conversions, C-style `for`, `break`/`continue`, static arrays with literals,
indexing, always-on bounds checks, `sizeof`/`alignof`, address-of, pointer deref inside
`unsafe` blocks with mandatory SAFETY comments, null checks, and struct value types with
fields, aggregate initializers, `offsetof`, struct methods/constructors with `const` and
`private`/`public` enforcement, payload-free `enum`
types, `match` statements over integer/bool/enum constants, and by-value `for-in` over static
arrays, plus `->` member access, pointer indexing, pointer arithmetic, and deref assignment
inside `unsafe`, comptime `#if`/`#error`/`#warning`/`#hint`/`#assert` directives with
target/build constants and user defines (gated on `use std.comptime;`), `--dump-config`, and
multi-file unit graphs via `use a.b;` with `private`/`internal`/`public` visibility, and
C-compatible unions, `packed`/`align(N)` layout modifiers, and variant declarations with
construction (`V.Alt(...)`) and tag/payload `match`, plus reference-counted heap classes with
constructors, destructors, fields, and methods, plus interface declarations with static
conformance checks, `dynamic I` virtual dispatch, class-based `throw`/`try`/`catch`, and
catchable `IndexError`/`NullReferenceError` safety failures, `, `for ref`/`for const ref`
iteration, , `Error`/`Exception` root interfaces with interface catch, and `is`/`as` downcasts on
`dynamic I` values, and builtin `Option<T>`/`Result<T, E>` with postfix `?`, , builtin `String` literals, , `extern` C declarations/calls, , `noexcept`, , user-defined generic structs/functions, interface inheritance/default methods/upcasts/downcasts, and cross-unit conformance.
Not yet supported:
`try`/`throw`, destructors, by-reference iteration, class/union/variant, generics, strings,
and postfix `?`.

## Build

Requires a C++20 toolchain and LLVM 17 or newer.

```sh
cmake -S . -B build -DLLVM_DIR=<path>/lib/cmake/llvm
cmake --build build
ctest --test-dir build --output-on-failure
```

`LLVM_DIR` can be omitted when LLVM is installed under a known MSYS2 prefix. MSYS2 UCRT64,
MinGW64, and Clang64 are probed.

## Use

```sh
muc build hello.mu -o hello          # compile, link, and emit hello
muc build hello.mu -o hello --run    # ...and run it
muc --check hello.mu                 # front end plus HIR/MIR verification
muc --dump-tokens hello.mu           # inspect a stage: --dump-hir, --dump-mir, --dump-llvm
```

`muc build` links through a host C compiler: `--cc PATH` or the `MUC_CC` environment variable,
defaulting to `gcc`.

## Layout

```text
src/
  base/      IDs, arenas, interning, hashing, Result
  config/    target/build/language options, CompileContext, version
  source/    source manager, spans, line tables
  diag/      diagnostic IDs, sink, text/JSON render
  syntax/    lexer, AST, parser
  types/     type table, sizes, conversions
  hir/       typed HIR and verification
  mir/       CFG MIR and verification
  codegen/   LLVM IR and objects
lib/         standard library (reserved)
doc/         user-facing documentation, version history
tests/unit/  C++ unit tests (CTest)
history/     phase 0 compiler and docs, read-only
```
