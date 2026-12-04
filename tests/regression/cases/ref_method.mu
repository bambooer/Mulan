unit ref_method;

use cstd.stdio;

struct Counter {
    int base;

    void add_to(ref int x) { x = x + base; }
    void write(int n, ref int out) { out = n + base; }
    int read_only(const ref int x) { return x + base; }
}

class Box {
    int factor;
    Box() { factor = 0; }
    void scale(ref int x) { x = x * factor; }
    void fill(int n, ref int out) { out = n * factor; }
}

int main() {
    // SAFETY: the test driver only writes to stdout through C stdio.
    unsafe {
        Counter c = {3};
        int a = 5;
        c.add_to(a);
        printf(c"%d\n", a);

        int out = 0;
        c.write(2, out);
        printf(c"%d\n", out);

        const int k = 4;
        printf(c"%d\n", c.read_only(k));

        Box b = new Box();
        b.factor = 4;
        int v = 10;
        b.scale(v);
        int produced = 0;
        b.fill(3, produced);
        printf(c"%d %d\n", v, produced);

        Counter d = {1};
        d.add_to(c.base);
        printf(c"%d\n", c.base);
    }
    return 0;
}
