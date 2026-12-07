# Compiler audit — Round 2/10

Base: upstream `finlab/Mulan:main` at the current fork base.
Head: `bambooer/Mulan:audit/round-2`.

This round is intentionally isolated from Round 1 so the maintainer can review it independently.

## Findings and fixes

The round identified and addressed more than 20 independently actionable defects. Related call sites are grouped where they share one invariant; the list below distinguishes separate observable failure modes.

| # | Area | Reproduction / failure mode | Correction |
|---:|---|---|---|
| 1 | Strong reference counting | A second release when the strong count is already zero wraps the 32-bit count to `0xffffffff`, leaving a corrupt live allocation. | Trap strong-count underflow before decrement. |
| 2 | Weak reference counting | Releasing a weak handle with a zero weak count wraps the count and can leak the dead object. | Trap weak-count underflow before decrement. |
| 3 | MIR call verification | A caller is verified before a later callee whose parameter LocalId is malformed; indexing the callee parameter can access outside its locals. | Validate each callee parameter ID and type before indexing. |
| 4 | MIR capturing-delegate verification | An invalid environment TypeId reaches `TypeTable::info` before the verifier rejects it. | Validate the environment TypeId before type queries. |
| 5 | MIR capturing-delegate verification | Capture-count mismatch is diagnosed but iteration continues and indexes missing environment fields. | Return immediately after the count mismatch. |
| 6 | MIR array verification | An invalid NewArray destination is diagnosed, but subsequent code still indexes the destination local. | Stop validation after invalid destination. |
| 7 | MIR array verification | Invalid element/leaf TypeIds can reach TypeTable lookups while checking nested array shape. | Validate both TypeIds first. |
| 8 | MIR array verification | Multiplying nested fixed-array lengths can overflow the verifier's `static_count`. | Check multiplication bounds before multiplying. |
| 9 | MIR array-address verification | Invalid element TypeId reaches `pointer_to`, which indexes the type table. | Return immediately for an invalid element TypeId. |
| 10 | HIR catch verification | An invalid catch TypeId is queried with `is_class`/`is_interface`, which assumes a valid TypeId. | Validate catch type before querying it. |
| 11 | HIR variant verification | A TagCheck can name an alternative outside the variant's alternatives. | Validate the alternative index against the variant definition. |
| 12 | HIR borrow verification | A borrow-acquire destination can have a different type from the borrowed owner, producing malformed guard storage. | Require matching class/dynamic-array handle types. |
| 13 | HIR extern-store verification | An invalid explicit store TypeId reaches conversion logic without validation. | Check the TypeId before conversion queries. |
| 14 | HIR rethrow verification | A rethrow can carry only one of its raw-value/tag bindings, or bindings with invalid local IDs/types. | Require paired, in-range pointer/ulong bindings. |
| 15 | Integer formatting | A format width above 63 makes `snprintf` return the full required length while only 64 bytes are allocated; the String constructor reads past the buffer. | Allocate a second buffer sized from the measured output when needed. |
| 16 | Float formatting | A width or precision above the small buffer similarly causes a read past the 64-byte stack buffer. | Use the same measured-size formatting path. |
| 17 | Default float formatting | Formatting a large finite double with `%f` can exceed 64 bytes even without an explicit width. | Route default float helpers through the dynamic-size formatting path too. |
| 18 | String construction | Adding the heap header and terminator (`length + 9`) can wrap before allocation. | Guard unsigned addition and the String tag's maximum encodable length. |
| 19 | String concatenation | Adding left and right byte lengths can wrap, leading to an undersized allocation followed by copies. | Guard the length sum and encoded String length before allocation. |
| 20 | String padding | Adding the header/terminator to the padded output length can wrap before allocation. | Guard padded String length and allocation-size addition. |
| 21 | Dynamic arrays | A negative signed length is treated as an unsigned allocation length. Zero-sized elements make this especially dangerous because byte-size multiplication may not expose the negative value. | Reject negative lengths before size computation. |
| 22 | Dynamic arrays | `length * element_bytes + header_size` can overflow and allocate less storage than later indexing assumes. | Bound length against the maximum safe allocation size before multiplication/addition. |
| 23 | String-from-bytes allocation | A failed `malloc` is dereferenced while writing the reference-count header. | Check allocation result before any store. |
| 24 | String concatenation allocation | A failed `malloc` is dereferenced before the concatenated bytes are copied. | Check allocation result before any store/copy. |
| 25 | String padding allocation | A failed `malloc` is dereferenced before padding and source bytes are written. | Check allocation result before any store/copy. |
| 26 | String C-string copy | A failed `calloc` is passed to `memcpy`. | Check allocation result before copying. |
| 27 | Dynamic-array allocation | A failed `calloc` is dereferenced to initialize the array header. | Check allocation result before initializing the header. |
| 28 | Capturing-delegate environment | A failed `calloc` is dereferenced while initializing the environment and capture fields. | Check allocation result before initialization. |
| 29 | Class allocation | A failed `calloc` is dereferenced while initializing the object reference-count header. | Check allocation result before initialization. |

## Regression coverage added

- MIR malformed-call, malformed-capture environment, capture-count mismatch, invalid NewArray destination/type, invalid array-address type, and nested-array count overflow tests.
- HIR invalid catch type, unpaired rethrow binding, invalid variant alternative, borrow destination mismatch, and invalid extern-store type tests.
- Codegen IR checks for strong/weak reference-count underflow guards, long integer/float formatting, string/array size overflow guards, negative dynamic-array lengths, and allocation-failure branches.

## Verification status

The tests have been added but **have not been executed in a local build in this session**. No green status is claimed. CI/build validation is required before merge.

This round does not claim to fix the separately documented System V AMD64 aggregate ABI issue.
