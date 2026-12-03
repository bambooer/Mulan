unit generic_const_member;

use cstd.stdio;

struct KB<T> {
    const int K = 3;
    T v;
    KB() { }
    int k() const { return K; }
}

class KC<T> {
    const int K = 4;
    T v;
    KC() { }
    int k() const { return K; }
}

int main() {
    // SAFETY: the test driver only writes to stdout through C stdio.
    unsafe {
        KB<int> kb = KB();
        if kb.k() != 3 or kb.K != 3 { puts(c"struct const"); return 1; }
        KC<int> kc = new KC<int>();
        if kc.k() != 4 or kc.K != 4 { puts(c"class const"); return 2; }
        puts(c"generic const member ok");
    }
    return 0;
}