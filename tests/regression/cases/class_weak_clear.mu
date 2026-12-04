unit class_weak_clear;

use cstd.stdio;

unsafe int live;

class Target {
    int v;
    Target(int x) {
        v = x;
        // SAFETY: the test driver owns this counter.
        unsafe { live += 1; }
    }
    ~Target() {
        // SAFETY: the test driver owns this counter.
        unsafe { live -= 1; }
    }
    int get() { return v; }
}

class Node {
    weak Target next;
    Node() { next = null; }
    void link(Target t) { next = t; }
    bool has_next() {
        match next.upgrade() {
            Some(_): { return true; }
            None: { }
        }
        return false;
    }

    bool points_to(Target t) {
        match next.upgrade() {
            Some(x): { return x == t; }
            None: { }
        }
        return false;
    }
}

class Holder {
    weak Target n;
    Holder(Target x) { n = x; }
    ~Holder() { }
    bool has() {
        match n.upgrade() {
            Some(_): { return true; }
            None: { }
        }
        return false;
    }
}

int main() {
    // SAFETY: the test driver only writes to stdout through C stdio.
    unsafe {
        Node a = new Node();
        Target b = new Target(2);
        a.link(b);
        if not a.has_next() { puts(c"weak link fail"); return 1; }
        b = null;
        if a.has_next() { puts(c"weak not cleared on destroy"); return 1; }

        Target c = new Target(3);
        Holder h = new Holder(c);
        if not h.has() { puts(c"holder weak fail"); return 1; }
        c = null;
        if h.has() { puts(c"holder weak not cleared"); return 1; }
        h = null;

        Node d = new Node();
        Target e = new Target(5);
        Target f = new Target(6);
        d.link(e);
        d.link(f);
        e = null;
        if not d.points_to(f) { puts(c"weak overwrite stale null"); return 1; }
        f = null;
        if d.has_next() { puts(c"weak overwrite clear fail"); return 1; }

        puts(c"weak clear ok");
    }
    return 0;
}
