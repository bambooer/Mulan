# Language and implementation audit for build 701

The review starts at upstream commit `69c6121ed790133d7fb830048db82598a7860d8a`. Its public material is sufficient to check many concrete rules, but it does not define every interaction in the current language. In particular, a reader cannot reconstruct the entire 0.1 specification from the numbered rule references in the compiler.

## Which rules apply?

The archived language draft and its companion library draft describe the phase-0 compiler. The rewrite starts at build 308. For this review, an explicit later change in the version history takes precedence over the archived draft. A current test is evidence of intended behavior where its assertion directly exercises that behavior. Superseded rules, planned facilities and examples in an old test that the compiler can no longer parse were excluded from the defect count.

- [Historical language draft](https://github.com/finlab/Mulan/blob/draft-validation-b306/docs/SPEC.md) and [historical standard-library draft](https://github.com/finlab/Mulan/blob/draft-validation-b306/docs/StdLibSPEC.md)
- [Current documentation status](README.md), [build history](versions.md), [regression adaptation rules](../tests/regression/README.md) and [current library inventory](../libs/README.md)

| Mechanism | Current rule and how the mechanisms fit together | Limit of the public contract |
| --- | --- | --- |
| Storage, arrays and qualifiers | Build 687 supports nested fixed arrays and a one-dimensional reference-counted outer array. For `T[][N]`, only the outer dimension is dynamic. Adding element `const` preserves both storage kind and length. Forward declarations need a stable type identity while their by-value layout is being completed. | The older draft's implicit decay and build 548's rectangular-array rules were superseded. Using either as a current acceptance test would produce false findings. |
| Strings and lexical rules | Build 701 gives immutable `String` a 32-byte value representation with static, inline and shared-owner forms. `c"…"` has its own NUL restriction. F-string interpolation is an ordinary expression inside source text, so escaping, expression completion and source locations must agree. | The draft's pointer-string and earlier class-based descriptions describe previous representations. The current build excludes native `String` from the C ABI. |
| Modules and conditional compilation | Builds 333, 611, 638 and 672 collectively determine left-to-right visibility, the selected import graph, unit naming and constants declared in active arms. A dead import must have no dependency edge, diagnostics or exported names. An active import must make its constants available to the very next condition. | These requirements span the lexer, directive processor, loader and semantic analysis. A missing-file test alone cannot detect unintended loading of a file that exists. |
| Errors, arithmetic and build profiles | Build 697 distinguishes debug overflow checks from release wrapping. Division by zero and signed minimum divided by minus one remain errors. Build 700 makes the selected profile relevant to the check, inspection and build commands. | Compile-time diagnostics and catchable runtime errors need separate tests. The same source and options should select the same conditional arm across commands. |
| Ownership, borrowing and concurrency | Build 547 implements counted runtime guards for reference iteration, including release on control-flow exits. The language also tracks moves. The sequential implementation of `para` can check some capture and type rules. | General borrow checking, guard propagation across library cursor chains, and actual concurrent execution are distinct promises. A sequential execution test cannot establish cross-thread behavior. |
| C interoperation and target support | Target facts, source legality, LLVM IR and the host calling convention are separate boundaries. Builds 559 and 576 describe Win64 aggregate coercion. The executable C helper distinguishes a correct semantic type from a correct calling sequence. A source check cannot establish that a C callee receives the right fields. | A list of target triples does not establish end-to-end C interoperability on each target. In particular, System V AMD64 aggregate classification requires independent verification. |

## Reproducible corrections

The following 32 groups conservatively count related failures once. The regression names and inputs are in the linked suites. The additional build and platform changes below are outside these 32 groups.

| # | Behavior observed before correction | Evidence after correction |
| ---: | --- | --- |
| 1 | A non-binary digit could split a binary literal into apparently valid tokens. | The lexer diagnoses the digit in the original numeric token. |
| 2 | A literal NUL byte in a C string escaped the restriction applied to its escaped spelling. | Both spellings receive a literal diagnostic. |
| 3 | The braces in a Unicode escape in formatted text started an interpolation. | The decoded scalar stays in the literal segment. |
| 4 | A valid expression prefix let an interpolation silently ignore the remaining tokens. | The fragment must end immediately after one expression. |
| 5 | Interpolation AST nodes and diagnostics pointed into a temporary source file. | Their spans resolve to the original file and literal spelling. |
| 6 | A function-type span began at the token following the return type. | The span includes the parameter list, arrow and result. |
| 7 | Trailing `const` could qualify an array element instead of the array. | The AST preserves the level on which the qualifier was written. |
| 8 | A prefix increment used as the step of a C-style `for` loop was rejected. | Prefix and postfix step statements are accepted. |
| 9 | A static method call used as a statement was mistaken for a declaration. | A discarded result parses as an expression statement. |
| 10 | A qualified array type at the beginning of a local declaration could parse as a member expression. | Both the qualified declaration and an ordinary indexed member expression parse correctly. |
| 11 | Grouping `std.comptime` with another import lost access to build constants. | The same import works singly and in a list. |
| 12 | The physical layout of a declaration or selected arm determined whether a later directive saw a constant. | Constants are recorded at complete active declarations, including multiline declarations and inline arms. |
| 13 | A constant inside a function's active arm became visible at unit scope. | The enclosing ordinary brace scope is preserved. |
| 14 | An inline arm closer could swallow a following declaration or mishandle an adjacent outer closer. | Remaining tokens are spliced into the correct enclosing scope. |
| 15 | Unary sign accepted a boolean operand but rejected a negative floating-point literal. | Both signs enforce numeric operand rules. |
| 16 | An ill-typed `#assert` also reported a failed boolean assertion. | Only the type/condition error is emitted. |
| 17 | An `#else` arm accepted a condition. | The directive processor rejects the extra operand. |
| 18 | An unterminated directive arm was reported at the beginning of the file. | The diagnostic points to the opening directive. |
| 19 | A qualified target enumeration member was visible before importing `std.comptime`. | Qualified members follow the import's point of visibility. |
| 20 | Directive equality compared unrelated target enum families as ordinary unequal values. | Comparing two different enum families produces a type error. |
| 21 | Signed minimum divided or reduced modulo minus one could wrap silently in a directive. | Constant evaluation checks overflow at the effective operand width. |
| 22 | A diagnostic underline crossing a tab was measured from column zero. | The underline uses the tab stops of the original source line. |
| 23 | A dead import of an existing file could add units, errors or a spurious cycle. | Only selected imports enter the graph. Tests also cover active cycles and constants that determine the next import. |
| 24 | A valid fixed-array length could collide with a dynamic-array type ID. | Constructed type families use distinct canonicalization tables. |
| 25 | Adding `const` could change an array's length or convert between fixed and dynamic storage. | Qualification conversions preserve the full array shape. |
| 26 | Ordinary numeric widening could fail for a top-level const-qualified destination. | Qualified numeric copies follow the widening rule. |
| 27 | A const view captured an incomplete aggregate's layout prematurely. | Its completeness, alignment and size follow the underlying declaration. |
| 28 | A nested fixed array could keep a zero-width layout after its element was completed. | Array layout reflects the completed element, including through another fixed array. |
| 29 | Parsing a target triple ignored empty or surplus components. | Malformed inputs fail while the supported triple list round-trips. |
| 30 | The loader could report a mismatched entry unit header yet return a successful load. | The diagnostic and load result agree. |
| 31 | A directory with the name of a module file hid a real source file in a later search root. | Resolution selects a regular source file in search order. |
| 32 | Check and inspection commands ignored the requested build profile or single-thread flag. | The same configuration reaches directive evaluation and lowering for all front-end commands. |

[Lexer tests](../tests/unit/lexer_test.cpp) · [Parser tests](../tests/unit/parser_test.cpp) · [Directive tests](../tests/unit/directive_test.cpp) · [Diagnostic tests](../tests/unit/diagnostic_test.cpp) · [Loader tests](../tests/unit/loader_test.cpp) · [Type tests](../tests/unit/type_table_test.cpp) · [Target tests](../tests/unit/target_info_test.cpp) · [Driver profile fixture](../tests/unit/fixtures/check_profile.mu)

## Build and platform findings

- LLVM 19.1.7 could not compile the original backend against the documented LLVM 17-or-newer requirement. The compatibility changes cover target-triple APIs, intrinsic declarations, the object-file enum and pointer types. Compilation and execution were tested with LLVM 19.1.7 on x86-64 Linux.
- On a Linux distribution whose C compiler links PIE executables by default, even the minimal example failed at the link step. Linux object emission now selects PIC. The Linux link also supplies the math library used by the standard C bindings.
- A freshly built executable with a bare output name was searched on the shell path. With an explicit path the original POSIX driver still returned 1 for a program that returned 23. The driver now runs the local output and decodes the child status. An uncaught exception diagnostic is flushed before abort, including when output is captured. The regression corpus identifies a platform abort symbolically.
- The existing over-limit expression-chain case could terminate before issuing its specified diagnostic in an unoptimized Linux build. The parser now bounds binary chains with the configured nesting limit, and the semantic builder uses a smaller stack frame for ordinary binary expressions.

## Verification and remaining limits

The build used CMake 3.31.6, GCC 14, C++20 and LLVM 19.1.7 on x86-64 Linux. The regression runner compiled and ran all positive programs and checked the expected diagnostic IDs for all negative programs. The suite totals are nested.

| Test layer | Result |
| --- | --- |
| Compiler C++ unit tests | 466 of 466 passed |
| Language regression corpus | 667 of 667 passed, including 301 positive and 366 diagnostic cases |
| Full CTest run, including both rows above | 300 of 301 passed |

The remaining failure was `cli_abi_c_structs`. The existing test now reaches its real C helper on Linux. The C side receives an incorrect field value when a small aggregate crosses the System V AMD64 boundary. The same check failed at the same point on upstream source with only the changes needed to compile against LLVM 19 and run the probe. The test stays enabled. A complete System V implementation needs consistent handling of parameter, return, callback and variadic cases. Windows and macOS execution were outside this run.

Target descriptions also carry hard-coded LLVM data layouts. Separate native-library checks found differences for x86-64 Linux on LLVM 17 and AArch64 on LLVM 19. The backend's strict layout check makes a successful x86-64 LLVM 19 build insufficient evidence for those combinations.
