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
    return 0;
}

int mutate() {
    V value = V.A(3);
    match value {
        A(ref x) if x > 2: { x = 5; }
        A(ref x): { return 1; }
        B: { return 2; }
    }
    match value {
        A(x): { return x - 5; }
        B: { return 3; }
    }
}

int main() {
    if classify(V.A(0)) != 1 { return 1; }
    if classify(V.A(2)) != 2 { return 2; }
    if classify(V.B) != 0 { return 3; }
    if mutate() != 0 { return 4; }
    return 0;
}