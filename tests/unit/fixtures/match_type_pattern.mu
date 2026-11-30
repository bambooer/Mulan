interface I {
    int f() const;
}

class C : I {
    C() { }
    int f() const { return 1; }
}

class D : I {
    D() { }
    int f() const { return 2; }
}

int class_match(C c) {
    match c {
        C x: { return x.f(); }
        null: { return 9; }
    }
    return 8;
}

int interface_match(I i) {
    match i {
        C x: { return x.f(); }
        D _: { return 2; }
        null: { return 9; }
        else: { return 8; }
    }
    return 8;
}

int main() {
    C c = new C();
    if class_match(c) != 1 { return 1; }
    if class_match(null) != 9 { return 2; }

    I ci = c;
    if interface_match(ci) != 1 { return 3; }
    I di = new D();
    if interface_match(di) != 2 { return 4; }
    I empty = null;
    if interface_match(empty) != 9 { return 5; }
    return 0;
}