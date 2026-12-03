// deep_parens.mu - 40 nested parentheses still compile and evaluate
unit deep_parens;

use cstd.stdio;

int main() {
    int x = ((((((((((((((((((((((((((((((((((((((((6 * 7))))))))))))))))))))))))))))))))))))))));
    // SAFETY: printf reads only a literal format and an int.
    unsafe {
        printf(c"%d", x);
        putchar(10);
    }
    return 0;
}
