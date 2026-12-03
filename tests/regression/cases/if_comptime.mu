unit if_comptime;

use std.comptime;
use cstd.stdio;

#if target_os == TargetOS.Windows {
    const int A = 1;
}
#else {
    const int A = 2;
}

#if target_pointer_bits == 64 {
    const int B = 64;
}
#else {
    const int B = 32;
}

int main() {
    // SAFETY: the test driver only writes to stdout through C stdio.
    unsafe {
        if A != 1 and A != 2 { puts(c"os condition failed"); return 1; }
        if B != 64 and B != 32 { puts(c"ptr_bits condition failed"); return 2; }
        puts(c"if comptime ok");
    }
    return 0;
}