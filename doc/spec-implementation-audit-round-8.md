# Compiler audit — Round 8/10

Base: `finlab/Mulan:main`.
Head: `bambooer/Mulan:audit/round-8`.

This round audits the standard library's UTF-8 code-point accessor.

## Finding and correction

| # | Area | Reproduction / failure mode | Correction |
|---:|---|---|---|
| 1 | `String.char_at` accepts malformed UTF-8 | `String.from_bytes` intentionally permits arbitrary byte sequences, but `char_at` inferred widths from any high-bit lead byte and masked continuation bytes without validating them. Overlong encodings, isolated continuation bytes, surrogate encodings, out-of-range code points, and malformed tails could be returned as if they were Unicode scalar values. | Validate legal lead-byte ranges, every continuation byte, E0/ED/F0/F4 boundary constraints, and truncation before decoding. Invalid sequences consistently throw `IndexError`. |

## Regression coverage

- `tests/unit/fixtures/string_char_at.mu`: malformed lead byte, invalid continuation, overlong sequence, surrogate encoding, and code point above U+10FFFF.
- Existing valid ASCII, two-byte, and three-byte code-point cases remain in the same fixture.

## Verification status

The fixture and implementation have been updated but **have not been compiled or executed in a local build in this session**. No passing result is claimed. CI/build validation is required before merge.

## Scope note

This round addresses validation at the code-point access boundary. The byte-oriented `String` API remains intentionally able to hold arbitrary bytes; this change does not make `from_bytes` eagerly validate input.