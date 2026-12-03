unit assign_same_rc;

use cstd.stdio;

// `b = a` when both already hold the same object keeps the count intact: the retain/release pair is
// skipped on the identical-pointer fast path, and a different source still releases the old value.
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

class Obj {
    int v;
    Obj(int x) { v = x; live_up(); }
    ~Obj() { live_down(); }
}

interface Named {
    int id();
}

class NamedObj : Named {
    int n;
    NamedObj(int x) { n = x; }
    int id() { return n; }
}

int main() {
    // SAFETY: the test driver only writes to stdout and touches its own counter.
    unsafe {
        Obj a = new Obj(1);
        Obj b = new Obj(2);
        if live_count() != 2 {
            return 1;
        }
        b = a;
        if live_count() != 1 {
            printf(c"different source leaked: %d\n", live_count());
            return 2;
        }
        b = a;
        if live_count() != 1 {
            printf(c"same source broke: %d\n", live_count());
            return 3;
        }
        b = null;
        if live_count() != 1 {
            printf(c"clearing broke: %d\n", live_count());
            return 4;
        }
        a = null;

        Named x = new NamedObj(7);
        Named y = x;
        y = x;
        if y.id() != 7 {
            printf(c"interface assign broke\n");
            return 5;
        }
        printf(c"assign same ok\n");
    }
    return 0;
}
