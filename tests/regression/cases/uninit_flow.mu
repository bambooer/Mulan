// uninit_flow — definite initialization of scalar locals: a local declared without an initializer is
// usable once every path that reaches the read has assigned it.
unit uninit_flow;

use cstd.stdio;

void fill(ref int slot) {
    slot = 7;                     // an out-parameter: the callee writes the caller's variable
}

int pick(bool c) {
    int y;
    if c {
        y = 1;
    } else {
        y = 2;
    }
    return y;                     // both paths assign
}

int main() {
    // SAFETY: the test driver only writes to stdout through C stdio.
    unsafe {
        int x;
        x = 3;
        printf(c"%d\n", x);

        printf(c"%d %d\n", pick(true), pick(false));

        int m;
        fill(m);
        printf(c"%d\n", m);

        int n = 0;
        int acc;
        acc = 0;
        for i in 0..3 {
            acc = acc + i;
        }
        n = acc;
        printf(c"%d %d\n", n, acc);
    }
    return 0;
}
