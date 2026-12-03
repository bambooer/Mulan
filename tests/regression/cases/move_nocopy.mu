unit move_nocopy;

use cstd.stdio;

nocopy struct Handle { int fd; }

int take(Handle h) { return h.fd; }

int main() {
    // SAFETY: the test driver only writes to stdout through C stdio.
    unsafe {
        Handle h = {};
        h.fd = 9;
        Handle k = move h;
        if k.fd != 9 { puts(c"moved"); return 1; }
        if take(move k) != 9 { puts(c"by value failed"); return 3; }
        puts(c"move_nocopy ok");
    }
    return 0;
}