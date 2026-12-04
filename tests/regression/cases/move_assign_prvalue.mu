unit move_assign_prvalue;

use cstd.stdio;
use std.mem;

unsafe int allocs;
unsafe int frees;

nocopy struct Buf {
    int* p;
    Buf(int n) {
        // SAFETY: test alloc.
        unsafe { p = mu_alloc(8 as usize) as int*; p[0] = n; allocs += 1; }
    }
    ~Buf() {
        // SAFETY: test free.
        unsafe { if p != null { frees += 1; mu_free(p as void*); p = null; } }
    }
    Buf(move Buf o) { p = o.p; o.p = null; }
    void operator=(move Buf o) {
        // SAFETY: test free old.
        unsafe { if p != null { frees += 1; mu_free(p as void*); } }
        p = o.p;
        o.p = null;
    }
}

int main() {
    // SAFETY: test driver.
    unsafe {
        {
            Buf a = Buf(1);
            a = Buf(2);
            a = Buf(3);
            printf(c"a.p[0]=%d\n", a.p[0]);
        }
        printf(c"allocs=%d frees=%d\n", allocs, frees);
    }
    return 0;
}

