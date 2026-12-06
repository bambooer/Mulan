unit move_receiver_resource;

use std.option;
use cstd.stdio;

class R {
    int v;
    R(int x) { v = x; }
    ~R() {
        // SAFETY: the test driver only writes diagnostics to C stdio.
        unsafe { printf(c"drop\n"); }
    }
    int get() const { return v; }
}

int main() {
    Option<R> o = Some(new R(3));
    R r = (move o).unwrap();
    // SAFETY: the test driver only writes diagnostics to C stdio.
    unsafe { printf(c"get %d\n", r.get()); }
    return 0;
}
