unit class_nested;

use cstd.stdio;

unsafe int live;

class C {
    int v;
    C(int x) {
        v = x;
        // SAFETY: the test driver owns this counter.
        unsafe { live += 1; }
    }
    ~C() {
        // SAFETY: the test driver owns this counter.
        unsafe { live -= 1; }
    }
    int get() { return v; }
}

class Holder {
    C c;
    Holder(C x) { c = x; }
    ~Holder() { }
    C get() { return c; }
}

int main() {
    // SAFETY: the test driver only writes to stdout through C stdio.
    unsafe {
        Holder h = new Holder(new C(4));
        if h.get().get() != 4 { puts(c"nested new fail"); return 1; }
        if live != 1 { puts(c"nested new leak"); return 1; }
        h = null;
        if live != 0 { puts(c"holder dtor fail"); return 1; }
        puts(c"class nested ok");
    }
    return 0;
}