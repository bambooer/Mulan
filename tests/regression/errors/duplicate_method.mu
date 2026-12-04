unit duplicate_method;

struct S {
    int a;
    int f() { return 1; }
    int f() { return 2; }
}

int main() {
    S s = {0};
    return s.f();
}
