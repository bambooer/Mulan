unit ref_param_rc_generic;

use cstd.stdio;

unsafe int live;

class C {
    C() {
        // SAFETY: the test driver owns this counter.
        unsafe { live += 1; }
    }
    ~C() {
        // SAFETY: the test driver owns this counter.
        unsafe { live -= 1; }
    }
}

struct Box {
    int[] data;
    C c;
}

void touch<T>(ref T x) { }

void set_first(ref Box b, int v) { b.data[0] = v; }

int main() {
    // SAFETY: the test driver only writes to stdout through C stdio.
    unsafe {
        int total = 0;
        for k in 0..200 {
            Box b = {new int[4], new C()};
            b.data[0] = k;
            touch<Box>(b);
            set_first(b, k + 1);
            total = total + b.data[0];
        }
        printf(c"%d %d\n", total, live);
    }
    return 0;
}