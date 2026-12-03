unit charpad;

use cstd.stdio;

int main() {
    // SAFETY: the test driver only writes to stdout through C stdio.
    unsafe {
        char[8] b = "ab";
        if b[2] == 0 and b[7] == 0 and sizeof(b) / sizeof(b[0]) == 8 {
            puts(c"zero-padded ok");
        }
        puts(&b[0]);
    }
    return 0;
}