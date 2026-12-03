unit nocopy_ctorless_expr;

use cstd.stdio;

nocopy struct Token {
    int v;
    int tag;
}

int take(const ref Token t) {
    return t.v + t.tag;
}

int main() {
    // SAFETY: the test driver only writes to stdout through C stdio.
    unsafe {
        Token a = Token(5, 1);
        if a.v != 5 or a.tag != 1 { puts(c"positional"); return 1; }

        Token b = Token(tag = 2, v = 6);
        if b.v != 6 or b.tag != 2 { puts(c"named"); return 2; }

        if take(a) != 6 { puts(c"borrow"); return 3; }

        puts(c"nocopy ctorless ok");
    }
    return 0;
}