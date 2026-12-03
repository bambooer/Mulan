unit class_basic;

use cstd.stdio;

unsafe int live;

void live_up() {
    // SAFETY: the test driver owns this counter.
    unsafe { live += 1; }
}

void live_down() {
    // SAFETY: the test driver owns this counter.
    unsafe { live -= 1; }
}

int live_count() {
    // SAFETY: reading the test-driver counter.
    unsafe { return live; }
}

class Counter {
    int v;
    Counter(int start) { v = start; live_up(); }
    ~Counter() { live_down(); }
    int get() { return v; }
    void set(int next) { v = next; }
}

int main() {
    // SAFETY: the test driver only writes to stdout and touches its own counter.
    unsafe {
        Counter a = new Counter(7);
        if a.get() != 7 { puts(c"ctor failed"); return 1; }
        if live_count() != 1 { puts(c"live failed"); return 1; }

        Counter b = a;               // shared strong reference
        if live_count() != 1 { puts(c"share failed"); return 1; }
        a = null; // drops only one reference
        if b.get() != 7 { puts(c"share get failed"); return 1; }
        if live_count() != 1 { puts(c"premature dtor"); return 1; }

        b.set(9);
        if b.get() != 9 { puts(c"set failed"); return 1; }

        Counter c = new Counter(1);
        c = b;                       // rebind: old object destructed, new object +1
        if live_count() != 1 { puts(c"rebind failed"); return 1; }

        b = null;
        if c.get() != 9 { puts(c"rebind get failed"); return 1; }
        if live_count() != 1 { puts(c"early dtor"); return 1; }

        c = null;
        if live_count() != 0 { puts(c"dtor failed"); return 1; }

        puts(c"class basic ok");
    }
    return 0;
}
