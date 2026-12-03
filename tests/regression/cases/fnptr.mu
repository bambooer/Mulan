unit fnptr;

use cstd.stdio;

extern void qsort(void* base, usize n, usize size, (const void*, const void*) => int cmp);

type Op = (int, int) => int;

int add(int a, int b) { return a + b; }
int mul(int a, int b) { return a * b; }

struct Cell {
    Op op;
    int seed;
}

int apply(Op f, int a, int b) { return f(a, b); }

void print_int(int v) {
    // SAFETY: the test driver writes to stdout through C stdio.
    unsafe {
        if v == 0 {
            putchar('0');
            return;
        }
        if v < 0 {
            putchar('-');
            v = -v;
        }
        int[20] digits = {};
        int i = 0;
        while v > 0 {
            digits[i] = v % 10;
            v /= 10;
            i += 1;
        }
        while i > 0 {
            i -= 1;
            putchar('0' + digits[i]);
        }
    }
}

int main() {
    // SAFETY: the test driver only writes to stdout through C stdio.
    unsafe {
        Op f = add;
        print_int(f(3, 4)); putchar('\n');
        f = mul;
        print_int(f(3, 4)); putchar('\n');
        print_int(apply(add, 10, 5)); putchar('\n');

        Op g = null;
        if g == null { puts(c"null"); }
        g = add;
        if g != null { puts(c"set"); }

        print_int(sizeof(Op) as int); putchar('\n');

        Cell c = { mul, 6 };
        print_int(c.op(c.seed, 7)); putchar('\n');

        Op[] ops = { add, mul };
        Op first = ops[0];
        Op second = ops[1];
        print_int(first(1, 2) + second(3, 4)); putchar('\n');

        auto out = putchar;
        out('!'); out('\n');
    }
    return 0;
}