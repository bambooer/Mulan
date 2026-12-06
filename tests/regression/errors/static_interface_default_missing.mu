unit static_interface_default_missing;

interface I {
    static int make();
}

struct S : I { }

int main() { return S.make(); }
