unit variant_match;

use cstd.stdio;

// `variant` declarations and `match`: expression and statement forms, guards,
// `else`, `ref` bindings that mutate the payload, and `match move`.
variant Value {
    Int int;
    Pair int, int;
    None;
}

int classify(Value v) {
    return match v {
        Value.Int(n) if n > 10: 100;
        Value.Int(n): n;
        Value.Pair(a, b): a + b;
        Value.None: -1;
    };
}

int main() {
    // SAFETY: the test driver only writes to stdout through C stdio.
    unsafe {
        printf(c"%d %d %d %d\n", classify(Value.Int(3)), classify(Value.Int(20)),
               classify(Value.Pair(4, 5)), classify(Value.None));

        Value v = Value.Int(7);
        match v {
            Value.Int(ref x): { x = 9; }
            Value.Pair(ref a, ref b): { a = 1; b = 2; }
            Value.None: { }
        }
        int after = match v { Value.Int(n): n; Value.Pair(a, b): a + b; Value.None: -1; };
        printf(c"%d\n", after);
        // A match expression without an expected type still infers its result in a
        // variadic argument, even after an arm-binding match on the same scrutinee.
        printf(c"%d\n", match v { Value.Int(n): n; Value.Pair(a, b): a + b; Value.None: -1; });

        Value m = Value.Pair(3, 4);
        int q = match move m {
            Value.Int(n): n;
            Value.Pair(a, b): a * b;
            Value.None: 0;
        };
        printf(c"%d\n", q);

        Value w = Value.None;
        match w {
            Value.Int(n): { printf(c"int\n"); }
            else: { printf(c"else\n"); }
        }
    }
    return 0;
}

