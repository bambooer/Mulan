unit if_generic_arm;

use cstd.stdio;

const bool ON = true;

#if ON {
struct G<T> {
    T v;
}
}
#else {
#error "the template arm was not selected"
}

int main() {
    // SAFETY: the test driver only writes to stdout through C stdio.
    unsafe {
        G<int> g = {};
        g.v = 7;
        if g.v != 7 { puts(c"generic arm failed"); return 1; }
        puts(c"generic arm ok");
    }
    return 0;
}