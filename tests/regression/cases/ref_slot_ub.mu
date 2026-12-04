unit ref_slot_ub;

use cstd.stdio;
use cstd.stdlib;

// The slot of a `ref`/`move` parameter must be pointer sized: values observed by the
// caller prove the pointer-sized slot did not clobber neighbouring storage.
unsafe int live;

struct Small { int v; }

nocopy struct Res {
    int* p;
    Res() {
        p = null;
        // SAFETY: the test driver owns this counter.
        unsafe { live += 1; }
    }
    ~Res() {
        // SAFETY: the pointer is null or came from malloc.
        unsafe { free(p as void*); live -= 1; }
    }
    Res(move Res o) { p = o.p; o.p = null; }
    void operator=(move Res o) {
        // SAFETY: release the old block once.
        unsafe { free(p as void*); }
        p = o.p;
        o.p = null;
    }
}

nocopy struct Val {
    int v;
    Val() { v = 41; }
    Val(move Val o) { v = o.v; }
    void operator=(move Val o) { v = o.v; }
    ~Val() { }
}

void bump(ref Small s) { s.v = s.v + 1; }

void bump_readonly(const ref Small s, int* out) {
    // SAFETY: the caller passes a live int pointer.
    unsafe { out[0] = s.v; }
}

int main() {
    // SAFETY: the test driver only writes to stdout through C stdio.
    unsafe {
        {
            Small s = {};
            s.v = 7;
            bump(s);
            if s.v != 8 { printf(c"ref struct %d\n", s.v); return 1; }

            int seen = 0;
            bump_readonly(s, &seen);
            if seen != 8 { printf(c"const ref %d\n", seen); return 2; }
        }

        {
            Small[] arr = new Small[2];
            arr[0].v = 1;
            arr[1].v = 2;
            for ref e in arr { e.v = e.v + 10; }
            if arr[0].v != 11 or arr[1].v != 12 { printf(c"for ref %d %d\n", arr[0].v, arr[1].v); return 3; }
        }

        {
            Val a = Val();
            Val b = move a;
            if b.v != 41 { printf(c"move ctor %d\n", b.v); return 5; }
        }

        {
            Res r = Res();
            if live != 1 { printf(c"live %d\n", live); return 6; }
        }
        if live != 0 { printf(c"leak %d\n", live); return 7; }

        puts(c"ref_slot_ub ok");
    }
    return 0;
}
