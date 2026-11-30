struct Inner {
    int v;
}

struct Outer {
    Inner inner;

    ref Inner get() { return inner; }
}

int main() {
    Outer o = Outer(Inner(1));
    o.get().v = 5;
    if o.inner.v != 5 { return 1; }
    o.get().v += 2;
    if o.inner.v != 7 { return 2; }
    return 0;
}