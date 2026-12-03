unit multi_index_op;

use cstd.stdio;

struct Grid {
    int[2, 3] values;
    ref int operator[](isize i, isize j) { return values[i, j]; }
}

struct Table {
    int[2, 2] v;
    ref int operator[](isize i, isize j) { return v[i, j]; }
}

int main() {
    // SAFETY: the test driver only writes to stdout through C stdio.
    unsafe {
        Grid g = {};
        g[1, 2] = 7;
        if g[1, 2] != 7 { puts(c"member multi-index failed"); return 1; }

        Table t = {};
        t[0, 1] = 9;
        if t[0, 1] != 9 { puts(c"multi-index failed"); return 1; }

        puts(c"multi index ok");
    }
    return 0;
}