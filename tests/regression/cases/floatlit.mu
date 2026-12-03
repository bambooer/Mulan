unit floatlit;

use cstd.stdio;

int main() {
    // SAFETY: the test driver only writes to stdout through C stdio.
    unsafe {
        float f = 1.5;        // literal adapts to float by context
        double d = 2.5;
        if f == 1.5 { puts(c"float literal ok"); }
        d = 3.5f;             // float -> double widening
        if d > 3.0 { puts(c"widen ok"); }
    }
    return 0;
}
