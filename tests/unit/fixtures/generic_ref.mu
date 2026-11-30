void set<T>(ref T x, T v) {
    x = v;
}

class Box {
    int v;

    Box(int x) { v = x; }
    void add<T>(ref int x, T y) { x = x + (y as int); }
}

int main() {
    int a = 1;
    set(a, 5);
    if a != 5 { return 1; }

    Box b = new Box(2);
    b.add(a, 3);
    if a != 8 { return 2; }
    return 0;
}