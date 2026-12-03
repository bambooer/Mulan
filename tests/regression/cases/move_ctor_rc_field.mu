unit move_ctor_rc_field;

use cstd.stdio;

unsafe int live;

class Res {
    int id;
    Res(int x) {
        id = x;
        // SAFETY: the test driver owns this counter.
        unsafe { live = live + 1; }
    }
    ~Res() {
        // SAFETY: the test driver owns this counter.
        unsafe { live = live - 1; }
    }
}

struct Holder {
    Res r;
    int tag;

    Holder(int x) {
        tag = x;
        r = new Res(x);
    }

    Holder(const ref Holder other) {
        tag = other.tag;
        r = other.r;
    }

    Holder(move Holder other) {
        tag = other.tag;
        r = other.r;
    }

    void operator=(const ref Holder o) {
        tag = o.tag;
        r = o.r;
    }

    void operator=(move Holder o) {
        tag = o.tag;
        r = o.r;
    }

    ~Holder() { }
}

nomove struct Sparse {
    Res r;
    int tag;

    Sparse(int x) {
        tag = x;
        r = new Res(x);
    }

    Sparse(const ref Sparse other) { tag = other.tag; }

    void operator=(const ref Sparse o) {
        tag = o.tag;
        r = o.r;
    }

    ~Sparse() { }
}

int main() {
    // SAFETY: the test driver only writes to stdout through C stdio.
    unsafe {
        Holder a = Holder(1);
        if live != 1 { puts(c"constructed"); return 1; }

        Holder b = a;
        if b.tag != 1 or live != 1 { puts(c"copy"); return 2; }
        if b.r != a.r { puts(c"copy shares"); return 3; }

        Holder c = move a;
        if c.tag != 1 { puts(c"move tag"); return 4; }

        {
            Sparse s = Sparse(7);
            Sparse t = s;
        }
        if live != 1 { puts(c"sparse leak"); return 5; }

        puts(c"move ctor rc ok");
    }
    return 0;
}