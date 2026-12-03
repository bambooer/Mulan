unit const_field_assign;

struct S {
    const int x;
    S() { x = 1; }
}

int main() {
    S s = S();
    s.x = 2;
    return 0;
}
