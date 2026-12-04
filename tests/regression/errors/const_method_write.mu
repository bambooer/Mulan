unit const_method_write;

class C {
    int v;
    C() { v = 0; }
    void set(int x) const { v = x; }
}

int main() {
    C c = new C();
    c.set(1);
    return 0;
}
