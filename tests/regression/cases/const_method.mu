unit const_method;

use cstd.stdio;

struct P {
    int x;
    int get() const { return x; }
    int mutate() { return 1; }
}

int main() {
    // SAFETY: the test driver only writes to stdout through C stdio.
    unsafe {
        P a = {7};
        const P b = {9};
        if a.get() != 7 {
            puts(c"non-const object calling const method failed");
            return 1;
        }
        if b.get() != 9 {
            puts(c"const object calling const method failed");
            return 2;
        }
        if a.mutate() != 1 {
            puts(c"mutating method failed");
            return 3;
        }
        puts(c"const method ok");
    }
    return 0;
}