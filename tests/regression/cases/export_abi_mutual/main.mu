unit main;

use cstd.stdio;
use exportabi.api;

int main() {
    // SAFETY: the test driver only writes to stdout through C stdio.
    unsafe {
        Pair p = {3, 4};

        // from another unit, into an exported function (C ABI: byval / sret)
        printf(c"export %d\n", take(p) as int);
        Pair q = make(7, 8);
        printf(c"export back %d %d\n", q.a as int, q.b as int);

        // and from an ordinary function of the library into its own exported functions
        printf(c"internal->export %d\n", via_export(p) as int);
        Pair r = via_make(7, 8);
        printf(c"internal->export back %d %d\n", r.a as int, r.b as int);
    }
    return 0;
}
