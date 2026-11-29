# Version history

`VERSION` is the single source of truth for both numbers:

- `version` — milestone version. `0.0.x` milestones do not promise compatibility; `0.1.0` is
  the first complete release.
- `build` — monotonic build counter. It increases with every compiler-code change; pure
  documentation/comment changes do not bump it.

## 0.0.1

#### build 308 — 2026-11-29

Start of the 0.1 compiler rewrite.

- New `src/` tree: `base`, `config`, `source`, `diag`.
- `TargetInfo` with the supported Windows/Linux/macOS/freestanding x86_64/aarch64 matrix,
  C layout facts, LLVM data layout strings, EH/CRT/atomic/threading facts.
- Stable diagnostic IDs with text and JSON rendering.
- `muc --version`, `--list-targets`, `--dump-target [TRIPLE]`.
- C++ unit tests wired into CTest.

The phase 0 compiler (build 307) is preserved under `history/phase0/` and is no longer built.

#### build 309 — 2026-11-29

Add the lexer and parser front end.

- `src/syntax/lex`: hard keywords and punctuators, nested block comments as trivia with
  `// SAFETY:` / `/// # Safety` detection, integer/float/char/string literals (including
  `c`/`b`/`r`/`f` prefixes, block and raw forms), escape validation, UTF-8 validation,
  CRLF/CR normalization, and lexical diagnostics with stable IDs.
- `src/syntax/ast`: source-shaped AST owned by an arena-backed `Program`.
- `src/syntax/parse`: recursive-descent parser for functions, parameters, blocks, local
  declarations, returns, and the full expression precedence table.
- `muc --dump-tokens FILE` and `muc --check FILE`.
- 26 new unit tests (60 total) and two CLI smoke tests.

Not yet supported: `if`/`while`/`for`/`match`/`try` statements, aggregate declarations,
generics, directives, and postfix `?` (ambiguous with `?:` until the errors chapter fixes
the disambiguation rule).
