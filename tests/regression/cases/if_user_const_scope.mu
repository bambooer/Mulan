unit if_user_const_scope;

use cstd.stdio;

const int N = 1;
const int M = 2;

struct S {
    #if N == 1 {
        int a;
    }
    #else {
        int b;
    }
}

int main() {
    // SAFETY: the test driver only writes to stdout through C stdio.
    unsafe {
        S s = {7};
        #if N == 1 {
            if s.a != 7 { puts(c"struct member condition failed"); return 1; }
        }
        #if M == 2 {
            puts(c"if scope ok");
        }
        #else {
            return 2;
        }
    }
    return 0;
}