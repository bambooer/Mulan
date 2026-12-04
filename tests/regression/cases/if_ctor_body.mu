unit if_ctor_body;

use cstd.stdio;

const bool FAST = false;

class Cfg {
    int mode;

    Cfg(int raw) {
#if FAST {
        mode = raw * 10;
}
#else {
        mode = raw;
}
    }
}

struct Pair {
    int a;
    int b;

    Pair(int v) {
#if FAST {
        a = v;
}
#else {
        a = v;
        b = v + 1;
}
    }
}

int main() {
    // SAFETY: the test driver only writes to stdout through C stdio.
    unsafe {
        Cfg c = new Cfg(3);
        if c.mode != 3 { puts(c"ctor-body #if failed"); return 1; }
        Pair p = Pair(7);
        if p.a != 7 or p.b != 8 { puts(c"struct ctor-body #if failed"); return 2; }
        puts(c"ctor body if ok");
    }
    return 0;
}

