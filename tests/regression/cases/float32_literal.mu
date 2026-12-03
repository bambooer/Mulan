// float32_literal — an `f` literal is normalized to f32 once; constants and runtime agree.
unit float32_literal;

use cstd.stdio;

const double K = 0.1f;

int main() {
    double a = 0.1f;
    // SAFETY: the test driver only writes to stdout through C stdio.
    unsafe {
        if a != K {
            puts(c"different");
            return 1;
        }
        puts(c"float32 literal ok");
    }
    return 0;
}
