unit is_iface;

use cstd.stdio;

interface Shape { double area(); }

class Circle : Shape {
    double r;
    Circle(double rr) { r = rr; }
    double area() { return 3.14 * r * r; }
}

class Square : Shape {
    double s;
    Square(double ss) { s = ss; }
    double area() { return s * s; }
}

int main() {
    // SAFETY: the test driver only writes to stdout through C stdio.
    unsafe {
        Shape c = new Circle(1.0);
        int hits = 0;
        if c is Circle {
            hits += 1;
        }
        if c is Square {
            printf(c"wrong match\n");
            return 1;
        }
        if c is Circle cc {
            if cc.area() > 3.0 {
                hits += 1;
            }
        }
        Shape n = null;
        if n is Circle {
            printf(c"null matched\n");
            return 2;
        }
        printf(c"hits=%d\n", hits);
    }
    return 0;
}