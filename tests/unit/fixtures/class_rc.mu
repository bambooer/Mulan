class C {
    int x;

    C(int v) { x = v; }
    int get() const { return x; }
}

C make(int v) {
    return C(v);
}

int main() {
    C a = C(1);
    C b = a;
    b = C(2);
    C c = make(3);
    return a.get() + b.get() + c.get() - 6;
}
