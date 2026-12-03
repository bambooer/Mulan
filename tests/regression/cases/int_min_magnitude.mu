unit int_min_magnitude;

// The minimum of a signed 64-bit type has no positive literal spelling: `-9223372036854775808` is
// the magnitude 2^63 negated. Only a directly applied unary `-` accepts that magnitude (C rule).

use cstd.stdio;

int main() {
    long a = -9223372036854775808;
    long b = -9223372036854775808l;
    // SAFETY: printf reads only literals and longs.
    unsafe {
        printf(c"%lld\n", a);
        printf(c"%d\n", a == b);
        printf(c"%lld\n", -9223372036854775808);
        printf(c"%d\n", -9223372036854775807 - 1 == a);
        printf(c"%d\n", a < 0 and a < -9223372036854775807);
    }
    return 0;
}
