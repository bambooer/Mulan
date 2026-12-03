unit class_cleanup;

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

class C {
    int v;
    C() { v = 0; live_up(); }
    ~C() { live_down(); }
}

int make_one() {
    C c = new C();      // not set to null: released by cleanup on return
    return 1;
}

void take(C c) {
    if c.v != 0 { }
}

int main() {
    // SAFETY: the test driver only writes to stdout and touches its own counter.
    unsafe {
        {
            C a = new C();
            if live_count() != 1 { puts(c"block live failed"); return 1; }
        }
        if live_count() != 0 { puts(c"block cleanup failed"); return 1; }

        int r = make_one();
        if r != 1 { puts(c"make failed"); return 1; }
        if live_count() != 0 { puts(c"return cleanup failed"); return 1; }

        for i in 0..3 {
            C l = new C();
        }
        if live_count() != 0 { puts(c"for cleanup failed"); return 1; }

        int i = 0;
        while i < 3 {
            C l = new C();
            i += 1;
        }
        if live_count() != 0 { puts(c"while cleanup failed"); return 1; }

        while true {
            C l = new C();
            if live_count() != 1 { puts(c"break live failed"); return 1; }
            break;
        }
        if live_count() != 0 { puts(c"break cleanup failed"); return 1; }

        int j = 0;
        while j < 3 {
            j += 1;
            C l = new C();
            continue;
        }
        if live_count() != 0 { puts(c"continue cleanup failed"); return 1; }

        {
            C a = new C();
            C b = a;        // shared reference
            a = null;
            if live_count() != 1 { puts(c"share live failed"); return 1; }
            if b.v != 0 { puts(c"share value failed"); return 1; }
        }
        if live_count() != 0 { puts(c"share cleanup failed"); return 1; }

        take(new C());              // temporary arg released after the call
        if live_count() != 0 { puts(c"temp arg cleanup failed"); return 1; }

        int q = (new C()).v;        // member access on a temporary receiver
        if q != 0 { puts(c"temp member failed"); return 1; }
        if live_count() != 0 { puts(c"temp member cleanup failed"); return 1; }

        new C();                    // expression statement discards the temporary
        if live_count() != 0 { puts(c"temp stmt cleanup failed"); return 1; }

        puts(c"class cleanup ok");
    }
    return 0;
}
