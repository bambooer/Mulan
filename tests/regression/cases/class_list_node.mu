unit class_list_node;

use cstd.stdio;

unsafe int live;

class Node {
    int v;
    Node next;
    weak Node prev;

    Node(int x) {
        v = x;
        next = null;
        prev = null;
        // SAFETY: the test driver owns this counter.
        unsafe { live += 1; }
    }
    ~Node() {
        // SAFETY: the test driver owns this counter.
        unsafe { live -= 1; }
    }
    int get() { return v; }
    Option<Node> prev_node() { return prev.upgrade(); }
    void append(Node n) { next = n; n.prev = this; }
}

int main() {
    // SAFETY: the test driver only writes to stdout through C stdio.
    unsafe {
        Node head = new Node(0);
        Node cur = head;
        for i in 1..5 {
            Node n = new Node(i);
            cur.append(n);
            cur = n;
        }
        if live != 5 { puts(c"live build failed"); return 1; }

        int sum = 0;
        Node walk = head;
        while walk != null {
            sum += walk.get();
            walk = walk.next;
        }
        if sum != 10 { puts(c"traverse failed"); return 2; }

        {
            Node back = head.next;
            match back.prev_node() {
                Some(p): { if p.get() != 0 { puts(c"weak prev failed"); return 3; } }
                None: { puts(c"weak prev none"); return 4; }
            }
        }

        cur = null;
        while head != null {
            Node nxt = head.next;
            head = null;
            head = nxt;
        }
        if live != 0 { puts(c"list cleanup failed"); return 5; }
        puts(c"class list ok");
    }
    return 0;
}

