unit weak_upgrade_match;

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
}

// Matching a direct `upgrade()` result must release the upgraded reference when the
// match statement ends (not at function teardown).
int main() {
    // SAFETY: the test driver only writes to stdout through C stdio.
    unsafe {
        Node a = new Node();
        Target b = new Target(2);
        Target keep = b;
        a.next = b;
        b = null;

        match a.next.upgrade() {
            Some(t): {
                if t.get() != 2 { puts(c"upgrade value"); return 1; }
            }
            None: { puts(c"upgrade none"); return 2; }
        }
        if live != 1 { puts(c"upgrade over-release"); return 3; }

        keep = null;
        if live != 0 { puts(c"upgrade leak"); return 4; }
        match a.next.upgrade() {
            Some(_): { puts(c"weak not cleared"); return 5; }
            None: { }
        }
        puts(c"weak upgrade match ok");
    }
    return 0;
}
