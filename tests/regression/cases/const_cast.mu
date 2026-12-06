unit const_cast;

use cstd.stdio;

const int Truncated = 2.9 as int;
const long Widened = 7 as long;
const byte Small = 200 as byte;

int main() {
    // SAFETY: the test driver only writes to stdout through C stdio.
    unsafe { printf(c"%d %d %d\n", Truncated, Widened as int, Small as int); }
    return 0;
}
