class C {
    int v;
    C(int x) { v = x; }
}

int main() {
    C c = new C(1);
    para {
        { if c.v == 1 { } }
        { if c.v == 1 { } }
    }
    return 0;
}