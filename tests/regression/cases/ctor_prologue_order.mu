unit ctor_prologue_order;

use cstd.stdio;

unsafe int seq;

int f(int tag) {
    // SAFETY: the test driver owns this counter.
    unsafe { seq = seq * 10 + tag; }
    return tag;
}

class Cfg {
public:
    const int a = 1;
    const int b;
    const int c;

    Cfg(int x) : c(f(3)), b(f(2)) { }
    int sum() const { return a + b + c; }
}

class Chain {
public:
    int n;
    Chain(int v) : n(v) {
        // SAFETY: the test driver owns this counter.
        unsafe { seq = seq * 10 + 9; }
    }
    Chain() : Chain(4) {
        // SAFETY: the test driver owns this counter.
        unsafe { seq = seq * 10 + 8; }
    }
    Chain(int x, int y) : Chain(x + y) {
        // SAFETY: the test driver owns this counter.
        unsafe { seq = seq * 10 + 7; }
    }
}

int main() {
    // SAFETY: the test driver only writes to stdout through C stdio.
    unsafe {
        Cfg c = new Cfg(0);
        if c.sum() != 6 { puts(c"default + list"); return 1; }
        if seq != 23 { puts(c"field order"); return 2; }
        seq = 0;
        Chain ch = new Chain(1, 2);
        if ch.n != 3 { puts(c"chain value"); return 3; }
        if seq != 97 { puts(c"chain order"); return 4; }
        puts(c"order ok");
    }
    return 0;
}

