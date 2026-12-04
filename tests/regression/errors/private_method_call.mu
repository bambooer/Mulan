unit private_method_call;

class C {
    int v;
    C() { v = 0; }
    private:
    int hidden() { return v; }
}

int main() {
    C c = new C();
    return c.hidden();
}
