// unsigned_range — an unsigned range for-in compares unsigned.
// The bounds are above the int range, so a signed comparison would fail; the two-step range keeps
// the test fast while still exercising the unsigned bound comparison.
unit unsigned_range;

use cstd.stdio;

int main() {
    // SAFETY: the test driver only writes to stdout through C stdio.
    unsafe {
        uint n = 0;
        for i in 2999999998u..3000000000u {
            n += 1u;
        }
        if n != 2u {
            puts(c"iterations");
            return 1;
        }
        puts(c"unsigned range ok");
    }
    return 0;
}
