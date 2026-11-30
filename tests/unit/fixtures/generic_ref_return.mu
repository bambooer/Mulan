ref int first<T>(ref int x, T y) {
    return x;
}

struct Box {
    int v;

    Box(int x) { v = x; }
    ref int get<T>(T dummy) { return v; }
}

int main() {
    int a = 3;
    if first(a, 1) != 3 { return 1; }
    Box b = Box(4);
    if b.get(0) != 4 { return 2; }
    return 0;
}