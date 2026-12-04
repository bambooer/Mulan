unit ref_param_write;

use cstd.stdio;
use std.mem;

unsafe int allocs;
unsafe int frees;

struct P {
    int x;
}

nocopy struct Buf {
    int* p;

    Buf() { p = null; }

    Buf(int n) {
        // SAFETY: the test allocates one int and frees it in the destructor.
        unsafe {
            p = mu_alloc(8 as usize) as int*;
            p[0] = n;
            allocs += 1;
        }
    }

    ~Buf() {
        // SAFETY: p was allocated by mu_alloc and is freed once.
        unsafe {
            if p != null {
                frees += 1;
                mu_free(p as void*);
                p = null;
            }
        }
    }

    Buf(move Buf o) {
        p = o.p;
        o.p = null;
    }

    void operator=(move Buf o) {
        // SAFETY: release the old block once, then take the source's block.
        unsafe {
            if p != null {
                frees += 1;
                mu_free(p as void*);
            }
        }
        p = o.p;
        o.p = null;
    }
}

void set_x(ref P p, int v) {
    P other = {};
    other.x = v;
    p = other;                 // replaces the caller's whole value
}

void refill(ref Buf b, int n) {
    b = Buf(n);                // the old value is released, the new one is moved in
}

int main() {
    // SAFETY: the test driver only writes to stdout through C stdio.
    unsafe {
        P a = {};
        a.x = 1;
        set_x(a, 42);
        printf(c"%d\n", a.x);

        {
            Buf buf = Buf(5);
            refill(buf, 6);
            printf(c"%d\n", buf.p[0]);
        }
        printf(c"%d %d\n", allocs, frees);
    }
    return 0;
}
