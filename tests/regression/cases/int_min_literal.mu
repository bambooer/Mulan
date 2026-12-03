// int_min_literal — the lowest int value is expressible as a constant and converts from hex.
unit int_min_literal;

use cstd.stdio;

const int MIN = -2147483647 - 1;

int main() {
    int a = -2147483647 - 1;
    if a != MIN {
        // SAFETY: printf reads only a literal format.
        unsafe { printf(c"int min\n"); }
        return 1;
    }
    int h = 0x80000000 as int;
    if h != a {
        // SAFETY: printf reads only a literal format.
        unsafe { printf(c"hex min\n"); }
        return 2;
    }
    if a + 1 != -2147483647 {
        // SAFETY: printf reads only a literal format.
        unsafe { printf(c"increment\n"); }
        return 3;
    }
    // SAFETY: printf reads only a literal format.
    unsafe { printf(c"int min ok\n"); }
    return 0;
}
