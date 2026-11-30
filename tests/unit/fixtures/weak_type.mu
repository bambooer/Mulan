class C {
    C() { }
    int f() const { return 1; }
}

int main() {
    C c = new C();
    Weak<C> w = c;
    Option<C> live = w.upgrade();
    match live {
        Some(x): { if x.f() != 1 { return 1; } }
        None: { return 2; }
    }

    w = null;
    Option<C> dead = w.upgrade();
    match dead {
        Some(x): { return 3; }
        None: { return 0; }
    }
}