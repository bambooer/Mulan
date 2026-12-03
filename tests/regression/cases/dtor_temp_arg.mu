unit dtor_temp_arg;

use cstd.stdio;

unsafe int live;

struct R {
    int v;
    R(int x) {
        v = x;
        // SAFETY: the test driver owns this counter.
        unsafe { live = live + 1; }
    }
    R(const ref R o) {
        v = o.v;
        // SAFETY: the test driver owns this counter.
        unsafe { live = live + 1; }
    }
    R(move R o) { v = o.v; }
    void operator=(const ref R o) { v = o.v; }
    void operator=(move R o) { v = o.v; }
    ~R() {
        // SAFETY: the test driver owns this counter.
        unsafe { live = live - 1; }
    }
    int value() { return v; }
}

struct Holder {
    int k;
    Holder(int x) { k = x; }
    int eat(R r) { return r.value() + k; }
}

void take(R r) { }

int main() {
    // SAFETY: the test driver only writes to stdout through C stdio.
    unsafe {
        take(R(1));
        if live != 0 { puts(c"free function argument leaked"); return 1; }

        Holder h = Holder(10);
        if h.eat(R(2)) != 12 { puts(c"method argument"); return 2; }
        if live != 0 { puts(c"method argument leaked"); return 3; }

        puts(c"dtor temp arg ok");
    }
    return 0;
}
