unit ctor_member_empty;

use cstd.stdio;

unsafe int live;

nocopy struct P {
    int id;
    P() {
        // SAFETY: test counter.
        unsafe { live += 1; }
        id = 9;
    }
    ~P() {
        // SAFETY: test counter.
        unsafe { live -= 1; }
    }
    P(move P o) { id = o.id; }
    void operator=(move P o) { id = o.id; }
}

struct Holder {
    P p;
    int n;
    // C++ member-initializer spelling: `p()` is zero-argument in-place construction.
    Holder(int v) : p(), n(v) { }
}

int main() {
    // SAFETY: the test uses stdout and its own counter.
    unsafe {
        {
            Holder h = Holder(5);
            printf(c"id=%d n=%d live=%d\n", h.p.id, h.n, live);
        }
        printf(c"after live=%d\n", live);
    }
    return 0;
}
