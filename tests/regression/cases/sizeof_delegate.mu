unit sizeof_delegate;

use cstd.stdio;

int main() {
    // SAFETY: the test driver only writes to stdout through C stdio.
    unsafe {
        printf(c"%ld\n", sizeof(delegate (int) => int));
    }
    return 0;
}
