// const_positions.mu — one compile-time evaluator feeds `step` and match ranges, so a unit-level
// `const` is accepted in both; target constants drive `#if`.
unit const_positions;

use std.comptime;
use cstd.stdio;

const int STEP = 2;
const int AL = 16;
const int MID = 5;

align(AL) struct Aligned {
    int a;
}

int main() {
    // SAFETY: the test driver only writes to stdout through C stdio.
    unsafe {
        int sum = 0;
        for i in 0..10 step STEP {
            sum = sum + i;
        }
        if sum != 20 { puts(c"const step failed"); return 1; }

        int v = 3;
        int r = 0;
        match v {
            0..MID: { r = 1; }
            else: { r = 2; }
        }
        if r != 1 { puts(c"const match range failed"); return 2; }

        if sizeof(Aligned) != 16 { puts(c"const align failed"); return 3; }
#if target_pointer_bits == 32 or target_pointer_bits == 64 {
        puts(c"const positions ok");
}
    }
    return 0;
}
