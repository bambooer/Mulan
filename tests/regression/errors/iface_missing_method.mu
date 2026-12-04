unit iface_missing_method;

interface I { int f(); }

class C : I {
    C() { }
    int f() { return 1; }
}

int main() {
    C c = new C();
    I i = c;
    return i.g();
}
