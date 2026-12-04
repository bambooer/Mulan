unit const_struct_as_removal;

use cstd.stdio;

// `as` is the explicit escape hatch, including const removal (S11: there is no `const_cast`).
// A value struct copies, so the write touches the copy only.
struct P {
    public int x;
    P(int v) : x(v) { }
}

int main() {
    // SAFETY: the test uses stdout.
    unsafe {
        const P c = P(1);
        P m = c as P;
        m.x = 9;
        if m.x != 9 { puts(c"as-removal did not produce a writable copy"); return 1; }
        if c.x != 1 { puts(c"the const original was modified"); return 2; }
        puts(c"const as removal ok");
    }
    return 0;
}
