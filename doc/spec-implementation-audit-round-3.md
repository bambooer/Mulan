# Compiler audit — Round 3/10

Base: `finlab/Mulan:main`.
Head: `bambooer/Mulan:audit/round-3`.

This round is isolated from the earlier audit branches and is intended for independent maintainer review.

## Findings and corrections

| # | Area | Reproduction / failure mode | Correction |
|---:|---|---|---|
| 1 | Unsigned decimal formatting | Interpolate a `ulong` value greater than `INT64_MAX`; the signed `%lld` helper prints a negative decimal value. | Add a dedicated unsigned decimal runtime helper and select it by source type. |
| 2 | F-string lexing | An f-string interpolation contains a nested string literal with a brace, e.g. `f"{ "}" }"`; the lexer mistakes the nested quote for the outer f-string terminator. | Track nested quotes, triple quotes, and comments while scanning interpolation expressions. |
| 3 | Composite type interning | `pointer_to(T)` and `array_of(T, 0)` share the same integer cache key and can return the wrong TypeId. | Use kind-tagged string keys for composite types. |
| 4 | Composite type interning | `dynamic_array_of(T)` shares its reserved key with a static array whose length is `0xFFFFFF00`. | Give dynamic arrays their own key namespace. |
| 5 | Static array layout | Nested fixed-array lengths can each fit in 32 bits while their product overflows the 64-bit type-layout bit count. | Check element-layout multiplication before constructing the outer array type. |
| 6 | Enum evaluation | An explicit enumerator value of `INT64_MAX` causes the compiler's implicit next-value counter to overflow. | Saturate the next-value counter at the maximum after reporting the out-of-range enum value. |
| 7 | Array range-fill evaluation | An inclusive initializer range ending at `INT64_MAX` overflows when computing `end + 1`; large ranges can also expand beyond the remaining array capacity. | Compute the distance in unsigned arithmetic, validate capacity first, and use a terminating inclusive loop. |
| 8 | Range-for induction | A range ending at the integer type's maximum can wrap the induction variable after the final iteration and loop indefinitely. | Check the next induction update against the type's representable limit and break before wraparound. |
| 9 | Range-for continue path | A guard appended to the user body would be skipped by `continue`, allowing the overflowing step to execute. | Put the overflow guard in the loop step block, which runs after both normal completion and `continue`. |
| 10 | Range-for index counter | The synthetic `isize` index counter can overflow on a range with more than `INT64_MAX` iterations. | Stop before incrementing the counter past its maximum. |
| 11 | Unsigned range steps | A negative step on an unsigned range is interpreted through unsigned conversion and can move in the wrong direction. | Reject negative steps for unsigned range types. |
| 12 | Range step conversion | A step literal outside the range type's width can be narrowed while the compile-time evaluator retains the wider value, making the loop guard disagree with the runtime step. | Validate the step against the bound type before building the loop. |
| 13 | Target integer semantics | AArch64 Linux has unsigned plain C `char`, but TypeTable treated `char` as signed on every target. | Carry `TargetInfo.char_signed` into TypeTable and use it in signedness queries. |
| 14 | Imported constant comparison | `public const bool X = true == 1` was evaluated as a valid bool because the integer operand's unused boolean field defaulted to false. | Reject mixed bool/integer equality operands during unit-constant evaluation. |
| 15 | Imported constant arithmetic | A bool used in integer arithmetic was treated as integer zero and could be exported with a fabricated value. | Reject bool operands for arithmetic and bitwise operations. |
| 16 | Imported constant unary operators | `not 1` was evaluated using the integer value's default boolean field instead of being rejected. | Require a bool operand for logical-not. |
| 17 | Imported constant relational operators | Ordered comparisons on bool constants were evaluated using their default integer fields. | Reject bool operands for ordered comparisons. |
| 18 | Imported constant logical operators | `true and 1` was accepted because the evaluator read the integer operand's default boolean field. | Require two bool operands for logical-and/or. |
| 19 | Imported constant bitwise operators | Bitwise operations involving bool values were silently evaluated as integer operations. | Reject bool operands before evaluating bitwise/shift operations. |
| 20 | Float-to-integer constant conversion | The decimal upper-bound check rounds `INT64_MAX` to `2^63`, allowing `2^63` through before an out-of-range float-to-int cast. | Use the exact half-open interval `[-2^63, 2^63)`. |
| 21 | Diagnostic caret alignment | A two-byte Latin character such as `é` was counted as two terminal cells, shifting the caret even though it occupies one cell. | Decode UTF-8 code points and account for combining marks and wide/full-width ranges. |

## Regression coverage

- Codegen: unsigned 64-bit decimal formatting fixture and IR test.
- Lexer/parser: nested quoted string inside an f-string interpolation.
- TypeTable: pointer/static-array and dynamic/static-array interning collisions; target-specific plain-char signedness.
- HIR: nested array size overflow, enum counter overflow, inclusive range fill at `INT64_MAX`, range step bounds, and floating conversion at the int64 upper limit.
- Runtime: range-for boundary, large-step and `continue` cases added to the existing `range_forin` fixture.
- Loader: malformed bool/integer operations in imported unit constants.
- Diagnostics: caret alignment after a Latin accented code point.

## Verification status

The changes and regression tests have been committed to the round-specific branch, but **they have not been built or executed in a local environment in this session**. No passing test result is claimed. CI/build validation is required before merge.

The report deliberately counts distinct failure modes, not repeated test inputs.
