# Compiler audit — Round 7/10

Base: `finlab/Mulan:main`.
Head: `bambooer/Mulan:audit/round-7` (stacked on Round 6).

This round audits partial construction cleanup for class fields containing aggregate values with user destructors.

## Finding and correction

| # | Area | Reproduction / failure mode | Correction |
|---:|---|---|---|
| 1 | Constructor cleanup of destructor-bearing array/variant fields | Constructor unwind cleanup tracked initialization flags only for struct-typed fields. Arrays and variants containing user-destructor-bearing values could therefore be released unconditionally when a constructor failed before those fields had been constructed. For a zeroed variant whose first alternative carries a destructor-bearing payload, cleanup could invoke a destructor on an unconstructed payload. | Create per-field construction flags for every field whose type recursively contains a user destructor. Gate cleanup on that flag and use the type-appropriate raw-drop path only after construction completed. |

## Regression coverage

- `tests/unit/mir_test.cpp`: a constructor that throws while a destructor-bearing variant field is not yet marked constructed must route its release through a construction-flag branch.
- The same generalized flag mechanism covers static arrays and nested aggregate fields containing user destructors.

## Verification status

The focused MIR regression has been added but **has not been compiled or executed in a local build in this session**. No passing result is claimed. CI/build validation is required before merge.

## Dependency

This PR is stacked on Round 6 (`#50`) because the generalized cleanup flag must also use Round 6's destructor-aware lifecycle classification. Once Round 6 merges, this PR's diff against `main` will contain only the Round 7 changes.