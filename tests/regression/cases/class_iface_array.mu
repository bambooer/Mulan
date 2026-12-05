unit class_iface_array;

use cstd.stdio;

unsafe int live;

interface I { int f(); }

class C : I {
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
    int f() { return v; }
}

class Holder {
    I[2] items;
    Holder() {
        items[0] = null;
        items[1] = null;
    }
    ~Holder() { }
}

I[] make2() {
    I[] t = new I[2];
    t[0] = new C(1);
    t[1] = new C(2);
    return t;
}

int main() {
    // SAFETY: the test driver only writes to stdout through C stdio.
    unsafe {
        I[] r = make2();
        if r[0].f() + r[1].f() != 3 { puts(c"iface array return fail"); return 1; }
        if live != 2 { puts(c"iface array return rc fail"); return 2; }
        Holder h = new Holder();
        for i in 0..2 { h.items[i] = r[i]; }
        h = null;
        if r[0].f() != 1 { puts(c"iface array field rc fail"); return 3; }
        if live != 2 { puts(c"iface array field live fail"); return 4; }
        puts(c"iface array ok");
    }
    return 0;
}
