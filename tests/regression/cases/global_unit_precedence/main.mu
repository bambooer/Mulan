unit main;

use cstd.stdio;
use t;

struct S { int c; }
unsafe S t;

int main() {
    // SAFETY: the test driver only writes to stdout through C stdio.
    unsafe {
        t.c = 42;
        if t.c != 42 { puts(c"field"); return 1; }
        puts(c"global unit precedence ok");
    }
    return 0;
}