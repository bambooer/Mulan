unit struct_dtor_elem;

use cstd.stdio;

unsafe int live;
unsafe int dtors;

nocopy nomove struct S {
    int x;
    S() {
        x = 7;
        // SAFETY: the test driver owns these counters.
        unsafe { live = live + 1; }
    }
    ~S() {
        // SAFETY: the test driver owns these counters.
        unsafe {
            dtors = dtors + 1;
            live = live - 1;
        }
    }
}

int main() {
    // SAFETY: the test driver only writes to stdout through C stdio.
    unsafe {
        {
            S[] a = new S[3];
            if a.length() != 3 { puts(c"length"); return 1; }
            if a[0].x != 7 or a[2].x != 7 { puts(c"element not constructed"); return 2; }
            if live != 3 { puts(c"live"); return 3; }
        }
        if live != 0 { puts(c"leaked"); return 4; }
        if dtors != 3 { puts(c"dtors"); return 5; }
        puts(c"struct_dtor_elem ok");
    }
    return 0;
}
