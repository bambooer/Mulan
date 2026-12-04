unit class_weak;

use cstd.stdio;

class Target {
    int v;
    Target(int x) { v = x; }
    int get() { return v; }
}

class Node {
    weak Target next;
    Node() { next = null; }
    void link(Target t) { next = t; }
    Option<Target> peek() { return next.upgrade(); }
}

int main() {
    // SAFETY: the test driver only writes to stdout through C stdio.
    unsafe {
        Node a = new Node();
        Target b = new Target(2);
        Target keep = b;
        a.link(b);
        b = null;
        if keep.get() != 2 { puts(c"keep failed"); return 1; }
        match a.peek() {
            Some(t): { if t.get() != 2 { puts(c"weak read failed"); return 1; } }
            None: { puts(c"weak read failed"); return 1; }
        }
        keep = null;
        match a.peek() {
            Some(_): { puts(c"weak not cleared"); return 1; }
            None: { }
        }
        a = null;
        puts(c"class weak ok");
    }
    return 0;
}
