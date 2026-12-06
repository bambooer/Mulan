# Mulan

Mulan is a systems programming language that keeps C's low-level power (pointers, manual
memory, the C ABI) and adds modern language facilities on top of it.

This repository is the Mulan compiler. It is being rebuilt around the 0.1 architecture; the
previous compiler (build 307 and earlier) is available through the `draft-validation-b306`
git tag for reference only and is not built.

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

Supported today: functions and methods, parameters, local declarations, assignments
(including compound operators and `++`/`--`), `if`/`else if`/`else`, `while`, C-style `for`,
by-value and `for ref`/`for const ref` iteration, `break`/`continue`, Python-style
conditionals, `match` over integers/bools/enums/variants, integer/float/char/bool/string
literals, unary/binary operators, direct calls, implicit numeric widening, explicit `as`
conversions, static arrays with literals, always-on bounds checks, and `.length()`,
`sizeof`/`alignof`/`offsetof`, pointers and `unsafe` blocks with mandatory SAFETY comments,
null checks, structs/unions/enums/variants (including `packed`/`align(N)`), interfaces with
inheritance, default methods, static and `dynamic I` dispatch, `is`/`as` casts, cross-unit
conformance, reference-counted heap classes with constructors/destructors, class-based
`throw`/`try`/`catch` with `Error`/`Exception` roots, catchable
`IndexError`/`NullReferenceError`/`TypeCastError`, `noexcept`, builtin `Option<T>`/`Result<T, E>`
with postfix `?`, user-defined generic structs/functions, builtin `String` literals,
multi-file unit graphs via `use` with visibility, comptime directives, `extern` C
functions/globals, methods on generic structs, generic interfaces (including inheritance), interface arrays, compound and predicate constraints, chained access on
rvalues, non-capturing lambdas and delegates, weak `[weak x]` class captures, weak class fields
(`weak T`) with `upgrade()`, nested aggregate
initializers, named construction
arguments, constructor overloads, `new C(...)`, true `ref`/`const ref` parameters on free functions
and methods, `ref`/`const ref` returns (read and write through the call),
ref-returning `operator[]` reads/writes, moved-from tracking for `move`d variables, class handle
move transfer (source cleared to null), ref parameters on lifecycle hooks/operators/generic functions and methods/interface methods,
ref returns from interface and generic methods, compound assignment and field writes through ref returns,
class/interface `is`/`as`, dynamic interface subscript reads, dynamic interface arrays, declaration lists (`int a = 1, b = 2;`), for-in over ranges (`a..b` / `a..=b`), `for move` over arrays, and user containers (`length()` + `operator[]` or `next()`/`current()`), dynamic array literals, writes through dynamic interface ref subscripts,
variant payload `ref`/`const ref` bindings, unit-level compile-time `const` constants (including string literals), zero-initialized `unsafe` unit variables with field/index access, `nocopy`/`nomove` struct modifiers, static multi-dimensional arrays and `a[i,j]` subscripts, `T()` zero values in generic bodies, nullable class/interface values (null assignment/comparison and call null checks), `b"..."` byte strings, `r"..."` raw strings, `c"..."` C strings, `String.cstr()`, String `+`/`+=`, ordering and content equality, `else:` match fallback arms, integer range/guard patterns, variant/type/null match arms with guards, default arguments on free functions and methods, `extend D with I;` conformance extensions, explicit `Weak<T>` values, complete manual-lifecycle validation for hook-bearing structs, user-defined struct copy/move lifecycle hooks
(copy/move constructors and `operator=`), member operator overloading (arithmetic, bitwise/shift, 1-3 index `operator[]`,
comparison and compound assignment, with derived `!=`/`>`/`<=`/`>=`/`op=` forms), and the `para`
statement/expression forms.

Not yet supported: explicit `Weak<T>` library type, parallel `para` execution (sections currently run
sequentially), borrow checking, full manual-lifecycle completeness checks, ref-returning
`operator[]` writes,
multi-dimensional dynamic arrays, variant payload assignment, and non-printf f-string formatting
extensions. `Self` generic
constraints remain open, and static interface values use a 3-word representation rather than the
planned 2-word layout.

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

Without `-o`, `muc build` writes the platform default (`a.exe` on Windows, `a.out` elsewhere)
in the current directory; pass `-o` to keep generated programs out of the source tree.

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
