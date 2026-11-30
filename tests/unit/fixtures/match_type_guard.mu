class C {
    C() { }
    int f() const { return 1; }
}

int main() {
    C c = new C();
    match c {
        C x if false: { return 1; }
        C x: { return x.f() - 1; }
        null: { return 2; }
    }
    return 3;
}