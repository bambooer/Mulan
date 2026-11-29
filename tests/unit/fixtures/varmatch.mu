variant V {
    A;
    B int;
    Pair int, int;
}

int f(V v) {
    match v {
        V.A: { return 10; }
        V.B(x): { return x + 1; }
        V.Pair(a, b): { return a + b; }
    }
}

int main() {
    return f(V.A) - 10 + f(V.B(4)) - 5 + f(V.Pair(2, 3)) - 5;
}
