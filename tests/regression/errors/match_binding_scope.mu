unit match_binding_scope;

// A match arm binding is visible only inside that arm.

variant V {
    I int;
    N;
}

int main() {
    V v = V.I(7);
    match v {
        V.I(x): { if x == 7 { return 0; } }
        V.N: { }
    }
    return x;
}
