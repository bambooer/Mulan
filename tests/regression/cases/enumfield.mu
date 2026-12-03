unit enumfield;

use cstd.stdio;

enum Color { Red, Green, Blue }

struct S { Color c; int n; }

int main() {
    // SAFETY: the test driver only writes to stdout through C stdio.
    unsafe {
        S s = {Color.Green, 7};
        if s.c == Color.Green and s.n == 7 { puts(c"enum field ok"); }
        S z = {};
        if z.c == Color.Red { puts(c"enum zero ok"); }
    }
    return 0;
}
