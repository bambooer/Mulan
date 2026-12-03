unit copy_assign;

use cstd.stdio;
use cstd.stdlib;

unsafe int buffers;
unsafe int copies;

nomove struct Buf {
    int* p;
    int n;

    Buf(int size) {
        n = size;
        // SAFETY: the test driver owns its buffers.
        unsafe {
            p = malloc(size as usize) as int*;
            buffers = buffers + 1;
        }
    }

    Buf(const ref Buf other) {
        n = other.n;
        // SAFETY: the test driver owns its buffers.
        unsafe {
            p = malloc(n as usize) as int*;
            p[0] = other.p[0];
            buffers = buffers + 1;
            copies = copies + 1;
        }
    }

    void operator=(const ref Buf o) {
        // Copy-and-swap: the temporary owns the old buffer and releases it on exit.
        Buf tmp = o;
        int* tp = p;
        p = tmp.p;
        tmp.p = tp;
        int tn = n;
        n = tmp.n;
        tmp.n = tn;
    }

    ~Buf() {
        // SAFETY: the test driver owns this counter and its buffers.
        unsafe {
            free(p as void*);
            buffers = buffers - 1;
        }
    }
}

int main() {
    // SAFETY: the test driver only writes to stdout through C stdio.
    unsafe {
        {
            Buf a = Buf(8);
            a.p[0] = 42;

            Buf b = a;
            if b.p == null { puts(c"copy buffer"); return 1; }
            if b.p[0] != 42 { puts(c"copy content"); return 2; }
            if buffers != 2 { puts(c"buffers after copy"); return 3; }

            b = a;
            if b.p[0] != 42 { puts(c"assign content"); return 4; }
            if buffers != 2 { puts(c"buffers after assign"); return 5; }

            b = b;
            if b.p[0] != 42 { puts(c"self assign"); return 6; }
            if buffers != 2 { puts(c"buffers after self"); return 7; }
        }
        if buffers != 0 { puts(c"leak"); return 8; }

        printf(c"copies %d buffers %d\n", copies, buffers);
        puts(c"copy_assign ok");
    }
    return 0;
}