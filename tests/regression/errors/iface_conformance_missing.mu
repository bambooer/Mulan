unit iface_conformance_missing;

interface I { int f(); }

class C { C() { } }

int main() {
    C c = new C();
    I i = c as I;
    return 0;
}
