unit sizeof_operand;

use cstd.stdio;

struct P { int a; int b; }

int main() {
    int x = 5;
    P p = {1, 2};
    P* q = &p;
    // SAFETY: the test reads pointers and uses stdout.
    unsafe {
        // `sizeof(expr)` never evaluates the operand but must type it: `&x` is a pointer,
        // `*(&p)` is a struct value, and a member through an rvalue pointer is readable.
        printf(c"%ld %ld %ld %ld\n", sizeof(x), sizeof(&x), sizeof *(&p), sizeof *q);
        printf(c"%d %d\n", (*(&p)).a, (*(&p)).b);
    }
    return 0;
}
