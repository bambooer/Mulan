unit main;

use cstd.stdio;
use exportlib.api;

int main() {
    // SAFETY: the test driver only writes to stdout through C stdio.
    unsafe {
        if twice(21) != 42 { puts(c"export fn failed"); return 1; }
        Shape s = new Shape(3);
        if s.area() != 9 { puts(c"export class failed"); return 2; }
        puts(c"export ok");
    }
    return 0;
}
