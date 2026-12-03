// numeric_literals — `_` is accepted between digits in decimal/hex/binary/float literals.
unit numeric_literals;

use cstd.stdio;

int main() {
    int a = 1_000;
    int b = 0x1_ff;
    int c = 0b10_01;
    double d = 1_2.5_0;
    // SAFETY: the test driver only writes to stdout through C stdio.
    unsafe {
        if a != 1000 or b != 511 or c != 9 {
            puts(c"separators");
            return 1;
        }
        if d != 12.5 {
            puts(c"float");
            return 2;
        }
        puts(c"numeric literals ok");
    }
    return 0;
}
