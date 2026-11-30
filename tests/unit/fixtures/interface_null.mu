interface I {
    int f() const;
}

class C : I {
    C() { }
    int f() const { return 1; }
}

int main() {
    dynamic I i = null;
    if i != null { return 1; }
    try {
        int x = i.f();
    } catch (NullReferenceError e) {
        return 0;
    }
    return 2;
}