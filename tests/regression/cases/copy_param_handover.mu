unit copy_param_handover;

use cstd.stdio;
use cstd.stdlib;

unsafe int frees;

nomove struct Buf {
    int* p;

    Buf(int n) {
        // SAFETY: the test driver owns its buffers.
        unsafe {
            p = malloc(8 as usize) as int*;
            p[0] = n;
        }
    }

    Buf(const ref Buf o) {
        // SAFETY: the test driver owns its buffers.
        unsafe {
            p = malloc(8 as usize) as int*;
            p[0] = o.p[0];
        }
    }

    void operator=(const ref Buf o) {
        if &o == this { return; }
        if p != null {
            // SAFETY: the destination's old buffer is owned by this value.
            unsafe { free(p as void*); }
        }
        // SAFETY: the test driver owns its buffers.
        unsafe {
            p = malloc(8 as usize) as int*;
            p[0] = o.p[0];
        }
    }

    ~Buf() {
        // SAFETY: the test driver owns this counter and its buffers.
        unsafe {
            frees = frees + 1;
            if p != null {
                free(p as void*);
                p = null;
            }
        }
    }
}

void take(Buf b) { }

int main() {
    // SAFETY: the test driver only writes to stdout through C stdio.
    unsafe {
        Buf a = Buf(7);
        take(a);
        printf(c"after first %d %d\n", a.p[0], frees);
        take(a);
        printf(c"after second %d %d\n", a.p[0], frees);
    }
    return 0;
}