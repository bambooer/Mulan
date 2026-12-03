unit if_user_const;

use cstd.stdio;

const bool DEBUG = true;
const int LEVEL = 2;

#if DEBUG {
    const int A = 1;
}
#if LEVEL == 2 {
    const int B = 2;
}
#if LEVEL == 3 {
    const int C = 3;   // this arm is not selected
}

int main() {
    // SAFETY: the test driver only writes to stdout through C stdio.
    unsafe {
        if A != 1 { puts(c"bool condition failed"); return 1; }
        if B != 2 { puts(c"int condition failed"); return 2; }
        puts(c"if user const ok");
    }
    return 0;
}