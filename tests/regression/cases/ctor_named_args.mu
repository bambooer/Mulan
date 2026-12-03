unit ctor_named_args;

use cstd.stdio;

struct Point {
    int x;
    int y;
    Point(int a, int b) { x = a; y = b; }
}

class Box {
    int v;
    Box(int a) { v = a; }
}

int main() {
    // SAFETY: the test driver only writes to stdout through C stdio.
    unsafe {
        Point p = Point(b = 2, a = 1);
        Box bx = new Box(a = 7);
        printf(c"%d %d %d\n", p.x, p.y, bx.v);
        if p.x == 1 and p.y == 2 and bx.v == 7 { return 0; }
    }
    return 1;
}