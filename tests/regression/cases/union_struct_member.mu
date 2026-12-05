unit union_struct_member;

use cstd.stdio;

struct Pair { int a; int b; }

union Value {
    int i;
    Pair p;
}

int main() {
    Value v = {};
    v.p.a = 3;
    v.p.b = 4;
    // SAFETY: the test driver only writes to stdout through C stdio.
    unsafe { printf(c"%d %d %d\n", v.p.a, v.p.b, sizeof(Value) as int); }
    return 0;
}
