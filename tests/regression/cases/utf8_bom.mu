unit utf8_bom;

use cstd.stdio;

int main() {
    // SAFETY: the test driver only writes to stdout through C stdio.
    unsafe { puts(c"utf8 bom ok"); }
    return 0;
}