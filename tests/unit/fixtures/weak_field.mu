class Box {
    int v;

    Box(int x) { v = x; }
    int get() const { return v; }
}

class Holder {
    weak Box b;

    Holder(Box x) { b = x; }
    Option<Box> peek() const { return b.upgrade(); }
}

Holder make_dead_holder() {
    Box gone = new Box(9);
    Holder h = new Holder(gone);
    return h;
}

int main() {
    Box live = new Box(7);
    Holder h = new Holder(live);
    int r = 0;
    match h.peek() {
        Some(b): { r = b.get(); }
        None: { r = -1; }
    }
    if r != 7 { return 1; }

    Holder dead = make_dead_holder();
    int d = 0;
    match dead.peek() {
        Some(b): { d = b.get(); }
        None: { d = -1; }
    }
    if d != -1 { return 2; }
    return 0;
}