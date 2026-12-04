unit single_thread_rc;

use cstd.stdio;

// Reference counting stays correct without atomics: retain across a call, weak read, and
// handle reassignment.
class Node {
    int v;
    weak Node next;
    Node(int x) { v = x; next = null; }
    ~Node() { }
    int get() { return v; }
    void link(Node n) { next = n; }
    Option<Node> peek() { return next.upgrade(); }
}

int read(Node n) {
    return n.get();
}

int main() {
    // SAFETY: the test uses stdout.
    unsafe {
        Node a = new Node(1);
        Node b = new Node(2);
        Node keep = b;
        a.link(b);
        b = null;
        if read(a) != 1 { printf(c"read failed\n"); return 1; }
        if keep.get() != 2 { printf(c"keep failed\n"); return 2; }
        match a.peek() {
            Some(t): { if t.get() != 2 { printf(c"weak read failed\n"); return 3; } }
            None: { printf(c"weak read failed\n"); return 3; }
        }

        keep = null;
        a = null;
        puts(c"single-thread rc ok");
    }
    return 0;
}
