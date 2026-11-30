int add(int a, int b = 2) { return a + b; }

struct S {
    int v;

    int get(int x = 4) const { return v + x; }
}

int main() {
    S s = S(1);
    if add(1) != 3 { return 1; }
    if add(1, 5) != 6 { return 2; }
    if s.get() != 5 { return 3; }
    if s.get(2) != 3 { return 4; }
    return 0;
}