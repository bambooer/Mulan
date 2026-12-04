unit diamond_default;

use cstd.stdio;

// A default method inherited through a diamond interface is collected once.
interface Root {
    int tag();
    int value() { return 7; }
}
interface Left : Root { }
interface Right : Root { }

class Diamond : Left, Right {
    int t;

    Diamond() { t = 0; }
    int tag() { return t; }
}

int main() {
    // SAFETY: the test driver only writes to stdout through C stdio.
    unsafe {
        Diamond d = new Diamond();
        if d.value() != 7 { puts(c"default"); return 1; }
        puts(c"diamond default ok");
    }
    return 0;
}
