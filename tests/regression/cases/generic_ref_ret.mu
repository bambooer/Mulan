unit generic_ref_ret;

use cstd.stdio;

struct Pt {
    int x;

    void bump() { x += 1; }
    int get() { return x; }
}

struct Cell<T> {
    T v;

    ref T at() { return v; }
}

struct Num {
    int v;

    ref int at() { return v; }
}

int main() {
    // SAFETY: the test driver only writes to stdout through C stdio.
    unsafe {
        Cell<Pt> c = {};
        c.v.x = 0;
        c.at().x = 5;
        c.at().bump();
        int a = c.v.get();

        Num n = {};
        n.v = 0;
        n.at() = 7;

        if a == 6 and n.v == 7 { puts(c"generic ref ret ok"); }
    }
    return 0;
}
