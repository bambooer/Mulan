unit op_neg;

use cstd.stdio;

struct Bits {
    int v;

    Bits operator~() const {
        Bits r = {~v};
        return r;
    }
}

int main() {
    // SAFETY: the test driver only writes to stdout through C stdio.
    unsafe {
        Bits b = {0};
        Bits c = ~b;
        if c.v != -1 { puts(c"op~ fail"); return 1; }
        puts(c"op~ ok");
    }
    return 0;
}
