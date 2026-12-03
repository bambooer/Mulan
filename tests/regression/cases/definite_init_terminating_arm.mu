// definite_init_terminating_arm — a terminating else arm does not contribute to the initialized set.
unit definite_init_terminating_arm;

use cstd.stdio;

int f(bool c) {
    int x;
    if c { x = 1; } else { return 0; }
    return x;
}

int main() {
    // SAFETY: the test driver only writes to stdout through C stdio.
    unsafe {
        if f(true) != 1 { puts(c"value"); return 1; }
        puts(c"definite init terminating arm ok");
    }
    return 0;
}
