unit move_assign;

use cstd.stdio;
use cstd.stdlib;

unsafe int buffers;

struct Buf {
    int* p;

    Buf(int n) {
        // SAFETY: the test driver owns its buffers.
        unsafe {
            p = malloc(n as usize) as int*;
            p[0] = n;
            buffers = buffers + 1;
        }
    }

    Buf(const ref Buf o) {
        // SAFETY: the test driver owns its buffers.
        unsafe {
            p = malloc(o.p[0] as usize) as int*;
            p[0] = o.p[0];
            buffers = buffers + 1;
        }
    }

    Buf(move Buf o) {
        p = o.p;
        o.p = null;
    }

    void operator=(const ref Buf o) {
        if p != null {
            // SAFETY: the destination's old buffer is owned by this value.
            unsafe {
                free(p as void*);
                buffers = buffers - 1;
            }
        }
        // SAFETY: the test driver owns its buffers.
        unsafe {
            p = malloc(o.p[0] as usize) as int*;
            p[0] = o.p[0];
            buffers = buffers + 1;
        }
    }

    void operator=(move Buf o) {
        if p != null {
            // SAFETY: the destination's old buffer is owned by this value.
            unsafe {
                free(p as void*);
                buffers = buffers - 1;
            }
        }
        p = o.p;
        o.p = null;
    }

    ~Buf() {
        if p != null {
            // SAFETY: the buffer is still owned by this shell.
            unsafe {
                free(p as void*);
                buffers = buffers - 1;
            }
        }
    }
}

int main() {
    // SAFETY: the test driver only writes to stdout through C stdio.
    unsafe {
        {
            Buf a = Buf(8);
            Buf c = Buf(16);
            if buffers != 2 { puts(c"setup"); return 1; }

            c = move a;
            if c.p == null { puts(c"destination"); return 2; }
            if c.p[0] != 8 { puts(c"payload"); return 3; }
            if buffers != 1 { puts(c"after move assign"); return 4; }
        }
        if buffers != 0 { puts(c"leak"); return 5; }

        printf(c"buffers %d\n", buffers);
        puts(c"move_assign ok");
    }
    return 0;
}