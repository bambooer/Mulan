unit struct_lifecycle;

use cstd.stdio;

unsafe int live;

nocopy nomove struct S {
    int v;
    S() { init(); live_up(); }
    S(int x) { v = x; live_up(); }
    ~S() { live_down(); }
    void init() { v = 9; }
    int get() { return v; }
}

void live_up() {
    // SAFETY: the unsafe unit variable is only mutated by this test driver.
    unsafe { live += 1; }
}

void live_down() {
    // SAFETY: the unsafe unit variable is only mutated by this test driver.
    unsafe { live -= 1; }
}

int live_count() {
    // SAFETY: reading the test-driver counter.
    unsafe { return live; }
}

int early(int x) {
    S a = S(1);
    if x > 0 {
        S b = S(2);
        return a.get() + b.get();
    }
    return a.get();
}

int main() {
    // SAFETY: the test driver only writes to stdout and touches its own counter.
    unsafe {
        {
            S a = S();
            S b = S(5);
            if a.get() != 9 { puts(c"default ctor failed"); return 1; }
            if b.get() != 5 { puts(c"arg ctor failed"); return 1; }
            if live_count() != 2 { puts(c"ctor live failed"); return 1; }
        }
        if live_count() != 0 { puts(c"dtor scope failed"); return 1; }
        if early(1) != 3 { puts(c"early return value failed"); return 1; }
        if live_count() != 0 { puts(c"early return dtor failed"); return 1; }
        int i = 0;
        while i < 3 {
            S s = S(i);
            i += 1;
            if i == 2 { continue; }
            if i == 3 { break; }
        }
        if live_count() != 0 { puts(c"loop dtor failed"); return 1; }
        puts(c"struct lifecycle ok");
    }
    return 0;
}
