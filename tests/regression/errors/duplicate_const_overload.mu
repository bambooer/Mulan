unit duplicate_const_overload;

class C {
    int v;
    C() { v = 0; }
    int f() { return 1; }
    int f() const { return 2; }
}

int main() {
    C c = new C();
    return c.f();
}
