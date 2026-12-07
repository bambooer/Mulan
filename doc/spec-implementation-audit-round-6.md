# Compiler audit — Round 6/10

Base: `finlab/Mulan:main`.
Head: `bambooer/Mulan:audit/round-6-rebased`.

This round audits destruction of user-defined lifecycle values nested inside aggregates.

## Findings and corrections

| # | Area | Reproduction / failure mode | Correction |
|---:|---|---|---|
| 1 | MIR ownership classification for destructor-only aggregates | A struct/array/variant can contain a user-destructor-bearing value while owning no reference-counted handle. The old `managed_value` predicate returned false, so assignments, temporary cleanup, and some scope exits did not schedule the required release path. | Treat destructor-bearing aggregates as lifecycle-managed while preserving the special direct-struct-destructor path. Route temporary structs through `emit_struct_drop`. |
| 2 | Variant payload release dispatch | LLVM's aggregate variant release helper considered only `needs_lifecycle(payload)`. A payload whose only lifecycle requirement was a nested user destructor was skipped, so the destructor was never called when the active alternative was destroyed. | Include destructor-bearing payloads in release-side alternative selection and dispatch; do not invoke copy/retain behavior for those payloads unless they independently need lifecycle retention. |
| 3 | Temporary struct destruction | Statement temporaries with a user destructor were skipped by generic temporary release because direct-destructor structs intentionally return false from `managed_value`. | Detect destructor-bearing struct temporaries and run the existing recursive struct-drop path before discarding the temporary. |

## Regression coverage

- `tests/unit/mir_test.cpp`: verifies that a local variant containing a destructor-only struct payload receives a MIR release.
- `tests/unit/codegen_test.cpp`: verifies generated LLVM IR includes the payload destructor call for that variant.
- The lowering change also covers nested structs and static arrays containing destructor-only values.

## Verification status

The focused regression tests have been added but **have not been compiled or executed in a local build in this session**. No passing result is claimed. CI/build validation is required before merge.

## Scope note

This round targets user-destructor propagation through MIR and aggregate release codegen. Exception-unwind ordering, borrow conflicts, and other lifecycle interactions remain for subsequent rounds.