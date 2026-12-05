unit class_array_return;

use cstd.stdio;

unsafe int live;

class C {
    int v;
    C(int x) {
        v = x;
        // SAFETY: the test driver owns this counter.
        unsafe { live += 1; }
    }
    ~C() {
        // SAFETY: the test driver owns this counter.
        unsafe { live -= 1; }
    }
    int get() { return v; }
}

C[] make() {
    C[] t = new C[2];
    t[0] = new C(5);
    t[1] = new C(6);
    return t;
}

int total(C[] arr) { return arr[0].get() + arr[1].get(); }

// The argument array is a temporary of this call; it drops when the function scope ends.
int temp_total() { return total(make()); }

int main() {
    // SAFETY: the test driver only writes to stdout through C stdio.
    unsafe {
        C[] r = make();
        if r[0].get() != 5 or r[1].get() != 6 { puts(c"array return fail"); return 1; }
        if live != 2 { puts(c"array return rc fail"); return 2; }
        int s = temp_total();
        if s != 11 { puts(c"array temp arg fail"); return 3; }
        if live != 2 { puts(c"array temp cleanup fail"); return 4; }
        puts(c"array return ok");
    }
    return 0;
}
