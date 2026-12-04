unit missing_return_method;

class C {
    C() { }
    int f() {
    }
}

int main() {
    C c = new C();
    return c.f();
}
