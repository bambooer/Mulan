unit bare_alt_non_generic;

use cstd.stdio;

variant V {
    A int;
    B;
}

int take(V v) {
    return match v {
        A(x): x;
        B: 0;
    };
}

V make(bool a) {
    if a { return A(4); }
    return B;
}

int main() {
    V v = A(7);
    V z = B;
    V w = make(true);
    V e = make(false);
    // SAFETY: the test uses stdout.
    unsafe {
        printf(c"%d %d %d %d %d\n", take(v), take(z), take(w), take(e), take(A(9)));
    }
    return 0;
}
