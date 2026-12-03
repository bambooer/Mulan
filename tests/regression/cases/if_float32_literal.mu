unit if_float32_literal;

use cstd.stdio;

#if 16777217.0f == 16777216.0 {
int main() {
    // SAFETY: the test driver only writes to stdout through C stdio.
    unsafe { puts(c"f32 equal"); }
    return 0;
}
}
#else {
int main() {
    // SAFETY: the test driver only writes to stdout through C stdio.
    unsafe { puts(c"f32 not equal"); }
    return 1;
}
}