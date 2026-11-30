ref int first(ref int x) {
    return x;
}

struct S {
    int v;

    ref int get() { return v; }
    const ref int peek() const { return v; }
}

int main() {
    int a = 3;
    if first(a) != 3 { return 1; }
    a = 5;
    if first(a) != 5 { return 2; }

    S s = S(4);
    if s.get() != 4 { return 3; }
    if s.peek() != 4 { return 4; }
    return 0;
}