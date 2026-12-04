unit class_eqmix;

use cstd.stdio;

// Identity equality across a class handle and interface views of the same object,
// including interface inheritance (`I2 : I1`).
interface I1 { int f(); }
interface I2 : I1 { }

class C : I2 {
    int v;
    C(int x) { v = x; }
    int f() { return v; }
}

int main() {
    // SAFETY: the test driver only writes to stdout through C stdio.
    unsafe {
        C c = new C(1);
        I2 b = c;
        I1 a = b as I1;
        if (a as I2) != b { puts(c"iface eq fail"); return 1; }
        if a != c { puts(c"class-iface eq fail"); return 2; }
        if a.f() != 1 { puts(c"dispatch fail"); return 3; }
        c = null;
        b = null;
        a = null;
        puts(c"eq mix ok");
    }
    return 0;
}

