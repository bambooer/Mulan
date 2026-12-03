unit missing_interface_member;

interface I { int f(); }

class C : I {
    int v;
    C() { v = 0; }
}

int main() {
    C c = new C();
    return 0;
}
