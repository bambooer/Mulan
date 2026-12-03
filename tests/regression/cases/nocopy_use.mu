unit nocopy_use;

use cstd.stdio;

nocopy struct Handle { int fd; }

struct Holder { Handle h; int n; }

void bump(ref Handle h) { h.fd = h.fd + 1; }

int main() {
    // SAFETY: the test driver only writes to stdout through C stdio and its own pointers.
    unsafe {
        Handle a = { 3 };
        if a.fd != 3 { puts(c"init"); return 1; }

        a.fd = 4;
        bump(a);
        if a.fd != 5 { puts(c"borrow"); return 2; }

        Handle* p = &a;
        p->fd = 6;
        if a.fd != 6 { puts(c"pointer"); return 3; }

        Holder o = {};
        o.h.fd = 7;
        o.n = 1;
        if o.h.fd != 7 { puts(c"field"); return 4; }
        if o.n != 1 { puts(c"host"); return 5; }

        puts(c"nocopy_use ok");
    }
    return 0;
}