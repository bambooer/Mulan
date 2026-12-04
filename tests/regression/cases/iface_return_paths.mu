unit iface_return_paths;

use cstd.stdio;

unsafe int live;

interface I { int f(); }

class C : I {
    int v;
    C(int x) {
        v = x;
        // SAFETY: test counter.
        unsafe { live += 1; }
    }
    ~C() {
        // SAFETY: test counter.
        unsafe { live -= 1; }
    }
    int f() { return v; }
}

I wrap(C c) { return c; }

I local_new() { C c = new C(2); return c; }

I direct_new() { return new C(3); }

int main() {
    // SAFETY: test driver.
    unsafe {
        {
            C c = new C(1);
            I j = wrap(c);
            printf(c"wrap live=%d\n", live);
            j = null;
            c = null;
            printf(c"wrap after=%d\n", live);
        }
        {
            I j = local_new();
            printf(c"local live=%d\n", live);
            j = null;
            printf(c"local after=%d\n", live);
        }
        {
            I j = direct_new();
            printf(c"direct live=%d\n", live);
            j = null;
            printf(c"direct after=%d\n", live);
        }
    }
    return 0;
}

