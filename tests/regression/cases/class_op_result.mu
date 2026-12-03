unit class_op_result;

use cstd.stdio;

unsafe int live;

class P {
    int v;
    P(int x) {
        v = x;
        // SAFETY: the test driver owns this counter.
        unsafe { live += 1; }
    }
    ~P() {
        // SAFETY: the test driver owns this counter.
        unsafe { live -= 1; }
    }
    int get() { return v; }

    static P operator+(P a, P b) { return new P(a.get() + b.get()); }
}

int main() {
    // SAFETY: the test driver only writes to stdout through C stdio.
    unsafe {
        P r = new P(1) + new P(2);
        if r.get() != 3 { puts(c"op new fail"); return 1; }
        if live != 1 { puts(c"op new leak"); return 1; }
        r = null;
        if live != 0 { puts(c"op new cleanup fail"); return 1; }
        puts(c"op new ok");
    }
    return 0;
}