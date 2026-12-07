# Compiler audit — Round 10/10

Base: `finlab/Mulan:main`.
Head: `bambooer/Mulan:audit/round-10` (stacked on Round 9).

This round audits the String formatting helpers used by f-string lowering.

## Findings and corrections

| # | Area | Reproduction / failure mode | Correction |
|---:|---|---|---|
| 1 | Float format-string injection | `String.__format_float` inserted its public `format` character directly into a C `snprintf` format string without validating it. A caller could supply a conversion such as `%n` (via `'n'`), causing a variadic type mismatch and undefined behavior. | Accept only the documented floating conversions (`f/F/e/E/g/G`) and reject all other specifiers before constructing the format string. |
| 2 | Formatting width and precision bounds | The helpers computed `width + 64` without checking the `snprintf` `int` result limit. Large widths/precisions could overflow the allocation-size calculation or make `snprintf` return a negative/invalid length that was silently converted to an empty or truncated String. | Reject widths and precisions above the safe `INT_MAX - 64` bound before constructing the format buffer or allocating output. Reject precision values below the documented `-1` sentinel. |

## Regression coverage

- `tests/regression/cases/string_api.mu`: invalid float format character is rejected.
- The same fixture verifies oversized integer width and floating precision are rejected before calling `snprintf`.

## Verification status

The library and regression fixture have been updated but **have not been compiled or executed in a local build in this session**. No passing result is claimed. CI/build validation is required before merge.

## Scope note

This completes the tenth audit batch, not a claim that the entire compiler is defect-free. Known cross-target ABI and platform-validation work remains separately documented in earlier audit reports.