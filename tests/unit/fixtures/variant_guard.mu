variant V {
    A int;
    B;
}

int classify(V value) {
    match value {
        A(x) if x > 1: { return 2; }
        A(x): { return 1; }
        B: { return 0; }
    }
}

int main() {
    if classify(V.A(0)) != 1 { return 1; }
    if classify(V.A(2)) != 2 { return 2; }
    if classify(V.B) != 0 { return 3; }
    return 0;
}