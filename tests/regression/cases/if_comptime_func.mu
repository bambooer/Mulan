unit if_comptime_func;

use std.comptime;
use cstd.stdio;

int main() {
    // SAFETY: the test driver only writes to stdout through C stdio.
    unsafe {
#if target_os == TargetOS.Windows {
        const bool IS_WIN = true;
}
#else {
        const bool IS_WIN = false;
}
        if IS_WIN != (target_os == TargetOS.Windows) {
            puts(c"comptime function mismatch");
            return 1;
        }
        puts(c"comptime func ok");
    }
    return 0;
}