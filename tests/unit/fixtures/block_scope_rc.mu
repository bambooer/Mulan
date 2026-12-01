interface Res {
    int get() const;
}

class Leaf : Res {
    int* live;
    int v;

    Leaf(int* p, int x) { live = p; v = x; }
    ~Leaf() {
        // SAFETY: live points at a live caller local
        unsafe { *live = *live + 1; }
    }
    int get() const { return v; }
}

int loop_count(int* live) {
    int sum = 0;
    for i, x in 0..3 {
        Leaf l = new Leaf(live, i as int);
        sum = sum + l.v;
    }
    // SAFETY: live points at a caller local
    unsafe {
        // l drops at each iteration end: 3 destructor calls
        if *live != 3 { return -1; }
    }
    return sum;
}

int early_exit(int* live) {
    for i, x in 0..10 {
        Leaf junk = new Leaf(live, i as int);
        if i == 2 { break; }
    }
    // SAFETY: live points at a caller local
    unsafe {
        // junk drops on every body exit including the break: i = 0, 1, 2
        if *live != 3 { return -2; }
    }
    Leaf keep = new Leaf(live, 1);
    Res r = keep;
    if r.get() != 1 { return -3; }
    return 0;
}

int main() {
    int live = 0;

    {
        Leaf a = new Leaf(&live, 1);
        if live != 0 { return 1; }
    }
    if live != 1 { return 2; }

    live = 0;
    if loop_count(&live) != 3 { return 3; }

    live = 0;
    if early_exit(&live) != 0 { return 4; }
    if live != 4 { return 5; }  // keep drops at return

    live = 0;
    {
        Leaf b = new Leaf(&live, 2);
        Leaf c = b;
        c = null;
        if live != 0 { return 6; }
    }
    if live != 1 { return 7; }
    return 0;
}
