unit struct_case;

use cstd.stdio;

struct Point {
    int x;
    int y;
}

// Value parameter: modifications inside the function hit a copy.
void nudge(Point p) {
    p.x += 100;
}

Point make_point(int x, int y) {
    auto p = Point();
    p.x = x;
    p.y = y;
    return p;
}

int main() {
    // SAFETY: the test uses stdout.
    unsafe {
        // Positional init and value-semantic copy.
        Point p = {3, 4};
        Point q = p;
        q.x = 10;
        printf(c"%d %d\n", p.x, q.x);

        // Named init; names may appear in any order.
        Point r = Point(x = 1, y = 2);
        Point s = Point(y = 9, x = 8);
        printf(c"%d %d\n", r.y, s.x);

        // Zero init.
        Point z = {};
        printf(c"%d %d\n", z.x, z.y);

        // Expression construction.
        auto c = Point(5, 6);
        auto zero = Point();
        printf(c"%d %d\n", c.y, zero.x);

        // Returning a struct assembled inside a function.
        auto made = make_point(7, 8);
        printf(c"%d %d\n", made.x, made.y);

        // Pass by value: changes inside the function do not propagate back.
        nudge(p);
        printf(c"%d\n", p.x);

        // Whole assignment copies the value.
        Point m = {1, 1};
        Point n = {2, 2};
        m = n;
        n.y = 99;
        printf(c"%d\n", m.y);

        if p.x == 3 and q.x == 10 and r.x == 1 and s.y == 9 and made.y == 8 {
            puts(c"struct ok");
        }
    }
    return 0;
}
