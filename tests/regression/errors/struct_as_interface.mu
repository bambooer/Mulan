unit struct_as_interface;

struct S { int a; }

class C : S {
    C() { }
}

int main() {
    C c = new C();
    return 0;
}
