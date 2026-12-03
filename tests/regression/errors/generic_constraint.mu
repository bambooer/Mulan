unit generic_constraint;

interface I { int f(); }

struct S { int x; }

int g<T: I>(T v) { return v.f(); }

int main() {
    S s = {1};
    return g(s);
}
