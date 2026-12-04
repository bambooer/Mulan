unit if_nested_cond;

use cstd.stdio;

const bool ON = true;

struct S {
    int a;
#if ON {
#if ON {
    int b;
}
#else {
    int z;
}
}
#else {
#error "outer arm dead"
}
    int c;
}

struct C {
    int v;
    C(int x) : v(x) {
#if ON {
        if v != 0 { }
}
#else {
#error "ctor arm dead"
}
    }
}

int main() {
    // SAFETY: the test driver only writes to stdout through C stdio.
    unsafe {
        S s = {};
        s.a = 1;
        s.b = 2;
        s.c = 3;
        if s.b != 2 { puts(c"nested member failed"); return 1; }
        C c = C(5);
        if c.v != 5 { puts(c"ctor failed"); return 2; }
        puts(c"nested ok");
    }
    return 0;
}
