// match_const_folding.mu — a unit-level compile-time constant is a valid match pattern, like a literal
// or an enum member.
unit match_const_folding;

use cstd.stdio;

const int K = 3;
const int LO = 10;
const int HI = 20;

int f(int x) {
    match x {
        K: { return 1; }
        LO..HI: { return 2; }
        else: { return 0; }
    }
}

int main() {
    // SAFETY: the test driver only writes to stdout through C stdio.
    unsafe {
        if f(3) != 1 { puts(c"const pattern failed"); return 1; }
        if f(10) != 2 or f(15) != 2 or f(19) != 2 { puts(c"const range failed"); return 2; }
        if f(20) != 0 or f(4) != 0 { puts(c"const range leaked"); return 3; }
        puts(c"const pattern ok");
    }
    return 0;
}
