unit rec_indirect_ok;

use cstd.stdio;

// Indirect recursion is fine as long as the cycle is broken by a pointer or a class
// handle: the layout stays finite.
struct Node {
    int v;
    Node* next;
}

class Link {
    public int v;
    public Link next;

    Link(int k) { v = k; }
}

T* skip<T>(T* p) { return p; }

int main() {
    // SAFETY: the test driver only writes to stdout through C stdio.
    unsafe {
        Node a = {};
        a.v = 1;
        Node b = {};
        b.v = 2;
        b.next = null;
        a.next = &b;
        printf(c"%d %d\n", a.v, a.next->v);

        Link l = new Link(7);
        l.next = null;
        printf(c"%d\n", l.v);
    }
    return 0;
}


