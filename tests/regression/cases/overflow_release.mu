unit overflow_release;

use cstd.stdio;

int add_one(int x) { return x + 1; }
int negate(int x) { return -x; }
int shift_left(int x, int n) { return x << n; }

int main() {
    int a = add_one(2147483647);
    int b = negate(-2147483647 - 1);
    int c = shift_left(1, 40);
    // SAFETY: the test driver only writes to stdout through C stdio.
    unsafe { printf(c"%d %d %d\n", a, b, c); }
    return 0;
}
