unit box;

use cstd.stdio;

class Box {
    int v;
    Box(int x) { v = x; }
    int get() { return v; }
}

int main() {
    // SAFETY: the test driver only writes to stdout through C stdio.
    unsafe {
        Box box = new Box(7);
        if box.get() != 7 { puts(c"local shadow failed"); return 1; }
        puts(c"local shadow ok");
    }
    return 0;
}