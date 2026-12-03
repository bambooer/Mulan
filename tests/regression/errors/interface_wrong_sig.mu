unit interface_wrong_sig;

interface I { int f(); }

class C : I {
    C() { }
    int f(int x) { return x; }
}

int main() {
    C c = new C();
    return 0;
}
