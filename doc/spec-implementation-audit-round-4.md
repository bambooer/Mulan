# Compiler audit — Round 4/10

Base: `finlab/Mulan:main`.
Head: `bambooer/Mulan:audit/round-4`.

This round targets aggregate object and tagged-variant layout. It is isolated from the earlier audit branches.

## Findings and corrections

| # | Area | Reproduction / failure mode | Correction |
|---:|---|---|---|
| 1 | Class object layout | A class with a very large static-array field can make field alignment/addition exceed the 32-bit byte-offset representation. The previous layout path narrowed offsets to `uint32_t` without proving they fit. | Use checked alignment and addition, reject unrepresentable field offsets, and mark the type layout invalid rather than retaining truncated offsets. |
| 2 | Class object size and borrow header | The final heap-object size and active-borrow offset were narrowed to 32-bit fields after unchecked padding and header addition. A large object could wrap `object_bits` or `borrow_offset`, producing an undersized allocation/layout contract. | Check padding, borrow-word placement, final byte count and bit-count conversion before storing either field. Apply the same validation to immediate class types and forward-declared classes. |
| 3 | Variant payload field offsets | A variant alternative with a large static-array payload followed by additional fields can place a later payload beyond the 32-bit payload-offset representation. The old code narrowed the offset before validating it. | Check each aligned payload offset before conversion; reject the entire variant layout if any offset is not representable. |
| 4 | Variant payload size and alignment | Adding payload sizes, aligning the payload area, and multiplying the final byte size by eight were unchecked. Overflow could produce a smaller variant layout than its payload requires. | Use checked add/alignment/bit conversion and mark invalid layouts incomplete. Propagate invalid nested payload layouts. |

## Regression coverage

- `tests/unit/type_table_test.cpp`: large class object rejected through both immediate and placeholder completion paths.
- `tests/unit/type_table_test.cpp`: variant with a payload offset beyond `uint32_t` rejected.
- HIR aggregate declaration and generic-instantiation paths now report a semantic diagnostic when class, struct, union, or variant layout is invalid.

## Verification status

The focused regression tests have been added but **have not been compiled or executed in a local build in this session**. No passing result is claimed. CI/build validation is required before merge.

## Scope note

This round addresses class heap-object and variant payload layout. Struct/union aggregate-layout arithmetic and the broader type-layout audit remain separate follow-up work; this PR does not claim the aggregate layout subsystem is fully audited.