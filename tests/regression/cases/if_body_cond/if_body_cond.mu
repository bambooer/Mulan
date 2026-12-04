unit if_body_cond;

use iflib.lib;
use cstd.stdio;

struct S {
    byte a;
#if K == 1 {
    long b;
}
#elif K == 7 {
    int b;
}
#else {
#error "the struct arm was not selected"
}
    byte c;
}

T twice<T>(T x) {
#if K == 7 {
    return x + x;
}
#else {
    return x;
}
}

int main() {
    // SAFETY: the test driver only writes to stdout through C stdio.
    unsafe {
        S s = {};
        s.a = 1;
        s.b = 2;
        s.c = 3;
        // Field order is layout: a@0, b@4, c@8 -> 12 bytes.
        if sizeof(S) != 12 {
            puts(c"member order lost");
            return 1;
        }

#if iflib.lib.K == 7 {
#if K == 7 {
    const int N = 3;
}
#else {
    const int N = 4;
}
}
#else {
#error "the cross-unit arm was not selected"
}

        if N != 3 {
            puts(c"nested body condition failed");
            return 2;
        }
        if twice<int>(21) != 42 {
            puts(c"generic if body failed");
            return 3;
        }
        puts(c"body cond ok");
    }
    return 0;
}
