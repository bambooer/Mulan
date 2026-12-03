unit const_iface_view;

use cstd.stdio;

interface IC {
    int f() const;
}

class Impl : IC {
public:
    int v;
    Impl(int x) : v(x) { }
    int f() const { return v; }
}

struct HoldsC {
public:
    const IC obj;
    HoldsC(IC o) : obj(o) { }
}

int main() {
    // SAFETY: the test driver only writes to stdout through C stdio.
    unsafe {
        HoldsC h = HoldsC(new Impl(7));
        if h.obj.f() != 7 { puts(c"const interface view failed"); return 1; }

        // A `const` interface view keeps its const methods.
        const IC view = new Impl(9);
        if view.f() != 9 { puts(c"const interface local failed"); return 2; }
        puts(c"const iface view ok");
    }
    return 0;
}
