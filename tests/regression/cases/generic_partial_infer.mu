unit generic_partial_infer;

use cstd.stdio;

struct Pair<A, B> { A a; B b; }

B second<A, B>(Pair<A, B> p) { return p.b; }
T pick<T, U, V>(T t, U u, V v) { return t; }
U id<T, U>(U u) { return u; }

int main() {
    // SAFETY: the test driver only writes to stdout through C stdio.
    unsafe {
        Pair<int, int> p = {};
        p.a = 1;
        p.b = 2;
        if second<int>(p) != 2 { puts(c"second"); return 1; }
        if pick<int>(7, 2, 3) != 7 { puts(c"pick"); return 2; }
        if id<int>(5) != 5 { puts(c"id"); return 3; }
        puts(c"generic partial infer ok");
    }
    return 0;
}