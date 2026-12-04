class Flag {
    int v;

    Flag() { v = 0; }
    void bump() { v = v + 1; }
}

class C {
    Flag f;

    C(Flag p) { f = p; }
    ~C() { f.bump(); }
}

int helper(Flag f) {
    C c = new C(f);
    return 0;
}

int main() {
    Flag f = new Flag();
    helper(f);
    return f.v - 1;
}
