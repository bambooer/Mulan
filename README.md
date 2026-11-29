# Mulan

Mulan is a systems programming language that keeps C's low-level power (pointers, manual
memory, the C ABI) and adds modern language facilities on top of it.

This repository is the Mulan compiler. It is being rebuilt around the 0.1 architecture in
`doc/`; the previous compiler (build 307 and earlier) is preserved under `history/phase0/` for
reference only and is not built.

## Status

Walking skeleton. The current tree provides:

- `src/base` — typed IDs, stable arenas, interning, hashing, `Result`
- `src/config` — `TargetInfo`, `BuildConfig`, `LanguageOptions`, `CompileContext`
- `src/source` — source buffers, spans, line tables
- `src/diag` — stable diagnostic IDs and text/JSON rendering
- a `muc` CLI with `--version`, `--list-targets`, and `--dump-target`

No lexer, parser, HIR, MIR, or codegen yet.

## Build

```sh
cmake -S . -B build
cmake --build build
ctest --test-dir build --output-on-failure
```

The toolchain is C++20. LLVM is not linked yet; it is required once codegen lands.

## Layout

```text
src/
  base/      IDs, arenas, interning, hashing, Result
  config/    target/build/language options, CompileContext, version
  source/    source manager, spans, line tables
  diag/      diagnostic IDs, sink, text/JSON render
lib/         standard library (reserved)
doc/         user-facing documentation, version history
tests/unit/  C++ unit tests (CTest)
history/     phase 0 compiler and docs, read-only
```
