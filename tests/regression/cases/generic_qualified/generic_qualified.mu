unit generic_qualified;

use qualgen.a;
use qualgen.b;
use cstd.stdio;

int main() {
    // SAFETY: the test driver only writes to stdout through C stdio.
    unsafe {
        // Two units export the same template; qualified calls select one.
        printf(c"%d %d\n", qualgen.a.pick(0), qualgen.b.pick(0));
        printf(c"%d %d\n", qualgen.a.pick<int>(0), qualgen.b.pick<int>(0));
    }
    return 0;
}