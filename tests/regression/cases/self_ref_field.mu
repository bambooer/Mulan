unit self_ref_field;

use cstd.stdio;

// An aggregate may name itself through a pointer, a class handle, or a weak
// field: the placeholder type is registered before the fields are lowered.
class Node {
    weak Node next;
    int v;

    Node(int x) { v = x; next = null; }
}

struct Link {
    Link* next;
    int v;
}

int main() {
    // SAFETY: the test driver only writes to stdout through C stdio.
    unsafe {
        Node a = new Node(1);
        Node b = new Node(2);
        a.next = b;
        b = null;
        match a.next.upgrade() {
            Some(t): { puts(c"weak not cleared"); return 1; }
            None: { }
        }

        Link x = Link(next = null, v = 5);
        Link y = Link(next = &x, v = 6);
        if y.next->v != 5 { puts(c"pointer field"); return 2; }
        y.next->v = 7;
        if x.v != 7 { puts(c"pointer write"); return 3; }

        puts(c"self ref field ok");
    }
    return 0;
}
