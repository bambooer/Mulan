interface I {
    int f() const;
}

class C : I {
    C() { }
    int f() const { return 1; }
}

int main() {
    C c = new C();
    if c is C == false { return 1; }
    C d = c as C;
    if d.f() != 1 { return 2; }

    I i = c as I;
    if i.f() != 1 { return 3; }

    C n = null;
    if n is C { return 4; }
    return 0;
}