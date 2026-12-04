unit duplicate_conformance;

interface I { int f(); }

class C : I, I {
    C() { }
    int f() { return 1; }
}

int main() { return 0; }
