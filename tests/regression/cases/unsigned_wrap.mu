// unsigned_wrap.mu — unsigned wraparound, division and modulo
unit unsigned_wrap;

use cstd.stdio;

int main() {
    // SAFETY: the test driver only writes to stdout through C stdio.
    unsafe {
        // ---- uint wraparound ----
        uint u = 0xFFFFFFFF;
        u += 1u;                        // wraps to 0
        printf(c"u=%u\n", u);

        uint w = 4;
        w = w - 5;                      // wraps to 4294967295
        printf(c"w=%u\n", w);

        // ---- ulong wraparound ----
        // 9223372036854775807 is the largest unsuffixed literal; the wrap is reached by arithmetic.
        ulong v = 9223372036854775807;
        v = v * 2 + 1;                  // 2^64-1
        printf(c"v=%llu\n", v);
        v += 1ul;                       // wraps to 0
        printf(c"v=%llu\n", v);

        // ---- division and modulo are unsigned ----
        uint big = 4294967295;
        printf(c"div=%u mod=%u\n", big / 3, big % 7);

        // ---- an int cast to uint is reinterpreted, not sign extended ----
        int b = -1;
        int a = 3;
        printf(c"cast=%d\n", (b as uint) > (a as uint));

        // ---- `>>` follows the operand's signedness: unsigned shifts are logical ----
        uint sh = 0x80000000;
        printf(c"shr=%u\n", sh >> 4);

        puts(c"unsigned wrap ok");
    }
    return 0;
}
