variant V {
    A int;
    B;
}

int main() {
    V v = V.A(3);
    match v {
        A(ref x): { x = 5; }
        B: { return 1; }
    }
    match v {
        A(x): { if x != 5 { return 2; } }
        B: { return 1; }
    }

    V w = V.A(7);
    match w {
        // SAFETY: the const ref binding is only read in this arm
        A(const ref y): { if y != 7 { return 3; } }
        B: { return 1; }
    }
    return 0;
}