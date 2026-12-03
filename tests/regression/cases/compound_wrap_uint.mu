unit compound_wrap_uint;

use cstd.stdio;

int main() {
    // SAFETY: the test driver only writes to stdout through C stdio.
    unsafe {
        uint u = 0;
        u += 1u;
        if u == 1 {
            printf(c"add ok\n");
        }
        u -= 2u;
        if u != 0 {
            printf(c"wrap ok\n");
        }
    }
    return 0;
}