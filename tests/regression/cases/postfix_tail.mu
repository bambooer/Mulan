unit postfix_tail;

use cstd.stdio;
use cstd.string;

class C {
    int v;
    C(int x) { v = x; }
    ~C() { }
    int get() { return v; }
}

int main() {
    // SAFETY: the test driver only writes to stdout through C stdio.
    unsafe {
        int n = strlen(c"abc") as int;
        if n != 3 { puts(c"len as fail"); return 1; }
        int x = new C(4).get();
        if x != 4 { puts(c"new dot fail"); return 1; }
        int m = sizeof(C) as int;
        if m != 8 { puts(c"sizeof fail"); return 1; }
        puts(c"postfix tail ok");
    }
    return 0;
}