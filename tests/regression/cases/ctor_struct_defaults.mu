unit ctor_struct_defaults;

use cstd.stdio;

struct Pair {
    const int a = 1;
    int b;
    Pair(int x) : b(x) { }
    Pair() : Pair(2) { }
    int sum() const { return a + b; }
}

struct Tagged {
    String tag;
    const int code = 9;
    Tagged(String t) : tag(t) { }
    int size() const { return tag.length() as int + code; }
}

int main() {
    // SAFETY: the test driver only writes to stdout through C stdio.
    unsafe {
        Pair p = Pair();
        if p.sum() != 3 { puts(c"struct default + delegate"); return 1; }
        Tagged t = Tagged("abc");
        if t.size() != 12 { puts(c"implicit struct ctor with a list"); return 2; }
        puts(c"struct defaults ok");
    }
    return 0;
}