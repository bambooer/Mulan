unit deep_recursion;

use cstd.stdio;

const int DEPTH = 10000;

unsafe int live;
unsafe int peak;

class Frame {
    int n;
    Frame(int v) {
        n = v;
        // SAFETY: the test driver owns these counters.
        unsafe {
            live += 1;
            if live > peak { peak = live; }
        }
    }
    ~Frame() {
        // SAFETY: the test driver owns these counters.
        unsafe { live -= 1; }
    }
}

int sum(Frame acc, int n) {
    if n == 0 {
        if acc.n != 0 { return -1; }
        return 0;
    }
    Frame f = new Frame(n);
    return sum(acc, n - 1) + n;
}

int main() {
    // SAFETY: the test driver only writes to stdout through C stdio.
    unsafe {
        Frame root = new Frame(0);
        int r = sum(root, DEPTH);
        printf(c"sum=%d live=%d peak=%d\n", r, live, peak);
        if r != 50005000 { puts(c"deep recursion sum failed"); return 1; }
        if live != 1 { puts(c"deep recursion leak"); return 1; }
        if peak != DEPTH + 1 { puts(c"deep recursion peak failed"); return 1; }
        puts(c"deep recursion ok");
    }
    return 0;
}