unit generic_arg_target;

use cstd.stdio;

T unwrap<T>(Option<T> m) {
    return 0 as T;
}

int main() {
    // SAFETY: the test driver only writes to stdout through C stdio.
    unsafe {
        int a = unwrap(Some(3));
        if a != 0 { puts(c"value"); return 1; }
        puts(c"generic arg target ok");
    }
    return 0;
}