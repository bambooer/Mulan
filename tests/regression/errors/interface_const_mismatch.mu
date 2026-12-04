unit interface_const_mismatch;

interface I { int f() const; }

class C : I {
    C() { }
    int f() { return 1; }
}

int main() {
    C c = new C();
    return 0;
}
