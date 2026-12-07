# Compiler audit — Round 4/10

Base: `finlab/Mulan:main`.
Head: `bambooer/Mulan:audit/round-4-rebased`.

This round targets aggregate class-object and tagged-variant layout arithmetic.

## Findings and corrections

| # | Area | Reproduction / failure mode | Correction |
|---:|---|---|---|
| 1 | Class object field offsets | Large fields can move later class-field starts beyond the 32-bit byte-offset representation. The old code narrowed offsets after unchecked alignment/addition. | Check field alignment and addition before storing offsets; invalidate the layout rather than publishing truncated offsets. |
| 2 | Class object size and borrow header | Final object size and active-borrow offset were narrowed to 32-bit fields after unchecked padding and header addition. | Check padding, borrow-word placement, final byte count and bit conversion in both immediate and forward-declared class construction. |
| 3 | Variant payload offsets | A large earlier payload can move a later payload start beyond the 32-bit offset representation. | Validate every aligned payload offset before narrowing and reject incomplete layouts. |
| 4 | Variant payload size | Payload-size addition, alignment and byte-to-bit conversion could overflow and publish an undersized variant. | Use checked addition/alignment/bit conversion and propagate invalid nested payload layouts. |

## Regression coverage

- TypeTable tests exercise oversized class layouts through immediate and placeholder completion paths.
- A variant test exercises a later payload offset beyond `uint32_t`.
- HIR reports invalid class/variant layouts during declaration and generic instantiation.

## Verification status

The focused tests have been added but **have not been compiled or executed in a local build in this session**. No passing result is claimed. CI/build validation is required before merge.

## Scope note

Struct/union and static-array layout arithmetic is handled separately in Round 5.