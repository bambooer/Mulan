unit generic_weak;

use cstd.stdio;

// A `weak` field inside a generic class stays weak after instantiation: it neither keeps
// the target alive nor is left dangling when the holder dies first.
unsafe int live;

class Node {
    public int id;
    Node(int i) {
        id = i;
        // SAFETY: the test driver owns this counter.
        unsafe { live += 1; }
    }
    ~Node() {
        // SAFETY: the test driver owns this counter.
        unsafe { live -= 1; }
    }
}

class Holder<T> {
    public weak Node peer;
    public T payload;

    Holder() { }
}

int main() {
    // SAFETY: the test driver only writes to stdout through C stdio.
    unsafe {
        Holder<int> h = new Holder<int>();
        Node n = new Node(7);
        h.payload = 3;
        h.peer = n;
        match h.peer.upgrade() {
            Some(p): {
                if p.id != 7 { printf(c"weak member\n"); return 1; }
            }
            None: { printf(c"weak read\n"); return 2; }
        }

        // the weak field must not hold a reference
        n = null;
        if live != 0 { printf(c"the weak field kept the target alive\n"); return 3; }
        match h.peer.upgrade() {
            Some(_): { printf(c"the weak field was not cleared\n"); return 4; }
            None: { }
        }

        // a second holder, this time dropped before the target
        Node m = new Node(8);
        h.peer = m;
        Holder<int> h2 = h;
        h2 = null;
        h = null;
        if live != 1 { printf(c"holder release\n"); return 5; }
        m = null;
        if live != 0 { printf(c"target release after the holder died first\n"); return 6; }

        printf(c"generic weak ok\n");
    }
    return 0;
}
