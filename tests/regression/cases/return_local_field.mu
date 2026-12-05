unit return_local_field;

use cstd.stdio;
use std.mem;

class C {
    public int x;
    C(int v) { x = v; }
    ~C() { }
}

int read_field() {
    C c = new C(5);
    return c.x;
}

int read_string() {
    String s = "abc";
    return s.length() as int;
}

int main() {
    // SAFETY: the test uses stdout.
    unsafe {
        printf(c"%d %d\n", read_field(), read_string());
    }
    return 0;
}
