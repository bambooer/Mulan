# Compiler audit — Round 5/10

Base: `finlab/Mulan:main`.
Head: `bambooer/Mulan:audit/round-5`.

This round covers static-array multiplication and struct/union value-layout arithmetic. It is isolated from the earlier audit branches.

## Findings and corrections

| # | Area | Reproduction / failure mode | Correction |
|---:|---|---|---|
| 1 | Nested static-array size multiplication | Each dimension can fit the language's 32-bit length limit while the product of element bits exceeds the 64-bit storage-size field. The type table previously multiplied without checking and could wrap to a smaller type. | Check the multiplication before interning the array type, mark invalid layouts incomplete, and report the error at type lowering. |
| 2 | Struct field offsets and final size | Large preceding fields can move later field starts beyond the 32-bit field-offset representation; unchecked alignment/addition and final byte-to-bit multiplication could truncate offsets or wrap the aggregate size. | Compute field offsets with checked alignment/addition, validate every stored offset, and validate final size before publishing the layout. Apply to immediate and forward-declared structs. |
| 3 | Union size and nested member validity | Union layout used unchecked byte rounding, padding and byte-to-bit multiplication, and could accept a member whose nested array layout was already invalid. | Validate each member's completed layout, use checked size/alignment arithmetic, and leave invalid unions incomplete rather than publishing a wrapped size. |

## Regression coverage

- `tests/unit/type_table_test.cpp`: nested static-array multiplication overflow.
- `tests/unit/type_table_test.cpp`: immediate and placeholder struct layout with a field offset beyond `uint32_t`.
- `tests/unit/type_table_test.cpp`: immediate and placeholder union containing an invalid nested array type.
- HIR now diagnoses invalid static arrays, structs, unions, and generic aggregate instances before code generation.

## Verification status

The focused regression tests have been added but **have not been compiled or executed in a local build in this session**. No passing result is claimed. CI/build validation is required before merge.

## Scope note

This round addresses static-array, struct and union layout paths. Other compiler stages and the remaining aggregate/ABI interactions are still under audit.