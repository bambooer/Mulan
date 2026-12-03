// const_ptr_write — a read-only pointer still writes through: `int* const p` may not be retargeted,
// but `*p = v` is a write to the pointee.
unit const_ptr_write;

use cstd.stdio;

int main() {
    // SAFETY: the test driver only writes to stdout through C stdio.
    unsafe {
        int x = 5;
        int* const p = &x;
        *p = 7;
        if x != 7 { puts(c"pointee write failed"); return 1; }

        // Both levels const: the pointer cannot be retargeted and the pointee is read-only.
        const int y = 9;
        const int* const q = &y;
        if *q != 9 { puts(c"const pointee read failed"); return 2; }

        puts(c"const pointer write ok");
    }
    return 0;
}
