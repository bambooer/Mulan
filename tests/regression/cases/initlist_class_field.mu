unit initlist_class_field;

use cstd.stdio;

class Cell2 {
    int v;
    Cell2(int x) : v(x) { }
}

struct Holder {
    Cell2 c;
    Holder(Cell2 x) : c(x) { }
}

struct OtherHolder {
    Cell2 c;
    OtherHolder(Cell2 x) : c(x) { }
}

int readIt(const Cell2 c) { return c.v; }

int main() {
    // SAFETY: the test driver only writes to stdout through C stdio.
    unsafe {
        Holder h = Holder(new Cell2(1));
        Cell2 local = h.c;
        if local.v != 1 { puts(c"init-list class field failed"); return 1; }

        OtherHolder ch = OtherHolder(new Cell2(2));
        if readIt(ch.c) != 2 { puts(c"struct handle field failed"); return 2; }
        if ch.c.v != 2 { puts(c"struct handle field read failed"); return 3; }
        puts(c"initlist class field ok");
    }
    return 0;
}