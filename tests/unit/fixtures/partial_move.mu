struct Inner {
    int v;
}

struct Outer {
    Inner a;
    Inner b;
}

int main() {
    Outer o = Outer(Inner(1), Inner(2));
    Inner x = move o.a;
    if o.b.v != 2 { return 1; }
    o.a = Inner(3);
    if o.a.v != 3 { return 2; }
    return x.v - 1;
}