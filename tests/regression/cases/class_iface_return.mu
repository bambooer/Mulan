unit class_iface_return;

use cstd.stdio;

unsafe int live;

interface I {
    I clone();
    int f();
    bool same(I x) { return this == x; }
}

class C : I {
    int v;
    C(int x) {
        v = x;
        // SAFETY: test counter.
        unsafe { live += 1; }
    }
    ~C() {
        // SAFETY: test counter.
        unsafe { live -= 1; }
    }
    I clone() { return new C(v); }
    int f() { return v; }
}

int main() {
    // SAFETY: test driver.
    unsafe {
        C c = new C(4);
        I i = c;
        I j = i.clone();
        if j.f() != 4 { puts(c"iface ret fail"); return 1; }
        if not i.same(c) { puts(c"iface this compare fail"); return 2; }
        j = null;
        c = null;
        i = null;
        if live != 0 { printf(c"iface ret live=%d\n", live); return 3; }
        puts(c"iface ret ok");
    }
    return 0;
}
