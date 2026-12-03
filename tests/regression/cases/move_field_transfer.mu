unit move_field_transfer;

use cstd.stdio;

unsafe int live;

class Cat {
    int v;
    Cat() {
        // SAFETY: the test driver owns this counter.
        unsafe { live = live + 1; }
    }
    ~Cat() {
        // SAFETY: the test driver owns this counter.
        unsafe { live = live - 1; }
    }
}

struct Holder { Cat c; int n; }

int main() {
    // SAFETY: the test driver only writes to stdout through C stdio.
    unsafe {
        {
            Holder a = {};
            a.c = new Cat();
            a.n = 7;
            if live != 1 { puts(c"ctor live"); return 1; }

            Holder b = move a;
            if live != 1 { puts(c"transfer live"); return 2; }
            if b.c == null { puts(c"destination"); return 3; }
            if b.n != 7 { puts(c"payload"); return 4; }
        }
        if live != 0 { puts(c"release live"); return 5; }

        puts(c"move_field_transfer ok");
    }
    return 0;
}