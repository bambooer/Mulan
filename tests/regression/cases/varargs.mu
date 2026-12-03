unit varargs;

use cstd.stdio;

int main() {
    // SAFETY: the test driver only writes to stdout through C stdio.
    unsafe {
        // Basic types.
        printf(c"%d %d\n", 42, -7);
        printf(c"%s\n", c"hello");
        printf(c"%c%c\n", 'A', 'B');
        printf(c"%f %.2f\n", 1.5, 2.25);
        printf(c"%lld\n", 1234567890123);

        // Default argument promotions: byte/short/bool -> int, float -> double.
        byte b = 200;
        short s = 300 as short;
        float f = 0.5;
        bool t = true;
        printf(c"%d %d %d %.1f\n", b, s, t, f);

        // Return value: printf returns the number of chars written.
        int n = printf(c"abc\n");
        printf(c"%d\n", n);

        // Multiple variadic arguments.
        printf(c"%s=%d,%d\n", c"pair", 1, 2);
    }
    return 0;
}