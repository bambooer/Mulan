// cast_fail_float_local — an out-of-range `double as int` in a function that also has a `float`
// local keeps its failure path valid; the path is emitted but not taken.
unit cast_fail_float_local;

use cstd.stdio;

int maybe_cast(double d, int flag) {
    if flag != 0 { return d as int; }
    return 0;
}

int main() {
    float f = 2.5;
    double d = 1e30;
    int x = maybe_cast(d, 0);
    // SAFETY: printf reads only a literal format and scalar values.
    unsafe {
        if x != 0 { printf(c"cast taken\n"); return 1; }
        printf(c"%.1f\n", f);
    }
    return 0;
}
