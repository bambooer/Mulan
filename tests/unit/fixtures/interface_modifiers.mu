interface I {
    int f() const;
}

interface J : I {
    override int f() const;
}

class C : J {
    C() {}
    int f() const { return 1; }
}

interface K : I {
    final override int f() const { return 2; }
}

class D : K {
    D() {}
}

int main() {
    C c = new C();
    D d = new D();
    return c.f() + d.f() - 3;
}

