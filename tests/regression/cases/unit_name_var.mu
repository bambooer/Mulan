unit unit_name_var;

use cstd.stdio;

// When a global/local shares the unit name, `v.field = x` must still be a valid lvalue
// (the name must not be treated as unit-qualified access).
struct S { int x; }

unsafe S unit_name_var;

int main() {
    // SAFETY: the test driver only writes to stdout through C stdio.
    unsafe {
        unit_name_var.x = 7;
        if unit_name_var.x != 7 { puts(c"global field assign failed"); return 1; }

        S unit_name_var = {2};  // local shadows the same-named global
        unit_name_var.x = 9;
        if unit_name_var.x != 9 { puts(c"local field assign failed"); return 2; }

        puts(c"unit name var ok");
    }
    return 0;
}
