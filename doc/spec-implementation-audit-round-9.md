# Compiler audit — Round 9/10

Base: `finlab/Mulan:main`.
Head: `bambooer/Mulan:audit/round-9-rebased`.

This round audits String ownership constructors and byte-length arithmetic.

## Findings and corrections

| # | Area | Reproduction / failure mode | Correction |
|---:|---|---|---|
| 1 | Exposed String storage constructors | `String.__from_owned(owner, count)` was a safe public method that accepted a count larger than the owner's actual length, allowing later safe String operations to read beyond the owned buffer. `__from_static` exposed a raw pointer/length contract as a safe method and accepted negative lengths. | Validate owned counts against `owner.length()`; make the static-pointer factory explicitly unsafe, document its lifetime/readability contract, and reject negative counts and null nonempty buffers. |
| 2 | String length addition | `String.operator+` added two signed lengths before allocation without checking overflow. A wrapped result could allocate a smaller buffer and then copy both inputs. | Check nonnegative lengths and the signed-size limit before addition or allocation. |
| 3 | C-string terminator allocation | `String.cstr` computed `len + 1` without checking the signed maximum, so the terminator-size calculation could wrap. | Reject invalid/maximum lengths before computing the allocation size. |
| 4 | StringBuilder capacity growth | `StringBuilder.reserve` computed `used + extra` and doubled capacity without overflow checks. A wrapped `needed` could incorrectly skip growth, and capacity doubling could wrap. | Check the requested length first and use bounded growth that falls back to the exact required size near the maximum. |
| 5 | Split result count | The number of split parts was incremented without a maximum guard. | Reject count overflow before incrementing. |

## Regression coverage

- `tests/regression/cases/string_api.mu`: rejects an owned-buffer length beyond the backing array.
- The same fixture exercises StringBuilder append, String concatenation, and C-string conversion with a synthetic maximum-length view, verifying overflow is trapped before any buffer read or allocation.

## Verification status

The library and regression fixture have been updated but **have not been compiled or executed in a local build in this session**. No passing result is claimed. CI/build validation is required before merge.

## Scope note

This round covers String length and ownership boundaries. It preserves the intentional byte-oriented behavior of `from_bytes`; UTF-8 validation remains the responsibility of code-point accessors such as `char_at` (covered in Round 8).