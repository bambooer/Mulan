unit dbgvars;

use cstd.stdio;

struct P {
    int x;
    int y;
}

int main(int argc, char** argv) {
    // SAFETY: the test driver only writes to stdout through C stdio.
    unsafe {
        int a = 42;
        long b = 1234567;
        float f = 1.5;
        P p = { 7, 9 };
        int* pa = &a;
        printf(c"%d %ld %f %d %d %d\n", a, b, f, p.x, p.y, *pa);
    }
    return 0;
}