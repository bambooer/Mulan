// `const int MAX = 2147483647; MAX + 1` wraps to the 32-bit minimum, so the condition is true.
unit if_int_wrap;

use cstd.stdio;

const int MAX = 2147483647;
const int MIN = -2147483647 - 1;

#if MAX + 1 == MIN {
int main() {
    // SAFETY: the test driver only writes to stdout through C stdio.
    unsafe { puts(c"int wrap"); }
    return 0;
}
}
#else {
int main() {
    // SAFETY: the test driver only writes to stdout through C stdio.
    unsafe { puts(c"int no-wrap"); }
    return 1;
}
}
