unit class_layout;

class C {
    int a;
    long b;
    C() { a = 1; b = 2; }
}

int main() {
    C c = new C();
    if sizeof(C) <= 0 { return 1; }
    if alignof(C) <= 0 { return 2; }
    if c.a != 1 or c.b != 2 { return 3; }
    return 0;
}
