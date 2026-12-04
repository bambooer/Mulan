unit sum_assign_release;

use cstd.stdio;

// A sum value owns its active payload: assigning over it releases the old payload, and a
// self-assignment must not free the value it is about to store.
unsafe int live;

class Obj {
    public int v;
    Obj(int x) {
        v = x;
        // SAFETY: the test driver owns this counter.
        unsafe { live += 1; }
    }
    ~Obj() {
        // SAFETY: the test driver owns this counter.
        unsafe { live -= 1; }
    }
}

variant Holder {
    Holds Obj;
    Empty;
}

int main() {
    // SAFETY: the test driver only writes to stdout through C stdio.
    unsafe {
        Holder h = Holder.Holds(new Obj(1));
        if live != 1 { return 1; }
        h = Holder.Holds(new Obj(2));
        if live != 1 { printf(c"assign leaked: %d\n", live); return 2; }
        h = Holder.Empty;
        if live != 0 { printf(c"unit assign leaked: %d\n", live); return 3; }
        h = Holder.Holds(new Obj(3));
        h = h;
        if live != 1 { printf(c"self assign broke: %d\n", live); return 4; }
        puts(c"sum assign rc ok");
    }
    return 0;
}
