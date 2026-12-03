# Regression corpus

This directory holds the language regression corpus ported from the phase 0
suite (`history/phase0/tests/cases`), rewritten to the current specification.

- `cases/` — `.mu` programs compiled and run by `muc`.
- `expected/` — expected stdout, plus optional `@exit <code>` and `@ <args>`
  marker lines.
- `run.py` — runner; compares program stdout and exit code.

Run all cases directly, through CTest, or filter by name:

```powershell
python tests/regression/run.py
python tests/regression/run.py --filter bitwise -v
ctest --test-dir build -R regression --output-on-failure
```

## Ported families

Expressions and literals (`arith`, `bitwise`, `bool_ops`, `deep_parens`,
`numeric_literals`, `int_suffix`, `int_min_literal`), floating point
(`floatlit`, `float32_literal`, `float_arith`), characters and Unicode
(`char_bytes`, `unicode_escape`, `literals`), integer widths and shifts
(`unsigned_wrap`, `unsigned_range`, `shift_unsigned`), enums (`enum_cmp`),
pointers (`addr_rules`), and `main` arguments (`main_args`).

## Adaptation rules

Only cases that are still valid under the current spec and are not already
covered by `tests/unit/fixtures` are ported here. Adaptations applied during
the port:

- `use std.cstdio` → `use cstd.stdio` (and the other `std.*` → `cstd.*`
  renames);
- extern calls are wrapped in `unsafe { ... }` with a `// SAFETY:` comment;
- string literals passed to C APIs use the `c"..."` form;
- locals are initialized (the current spec requires a definite initializer);
- user binary operators are `static` with two explicit parameters;
- `catch (T)` binds a name: `catch (T e)`;
- enum and match patterns are qualified (`Color.Red`);
- signed/unsigned and integer/float mixes use explicit `as` or suffixed
  literals.

Features removed from the current spec (implicit array-to-pointer decay,
contracts, `finally`, slices, `promote`, unit runtime initialization) are not
ported. Cases blocked by current compiler gaps are tracked separately.
