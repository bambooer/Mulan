// A `long` sum wraps at 64 bits, and the fold must not invoke the compiler's own undefined behaviour.
unit if_long_wrap;

use cstd.stdio;

const long MAX = 9223372036854775807;
const long MIN = -9223372036854775807 - 1;

#if MAX + 1 == MIN {
int main() {
    // SAFETY: the test driver only writes to stdout through C stdio.
    unsafe { puts(c"long wrap"); }
    return 0;
}
}
#else {
int main() {
    // SAFETY: the test driver only writes to stdout through C stdio.
    unsafe { puts(c"long no-wrap"); }
    return 1;
}
}
