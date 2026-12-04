unit class_construct_expr;

// A class is created with `new C` / `new C(...)`, never with `C(...)` (S04.1.R02.1).

class C { int v; }

int main() {
    C c = C();
    return 0;
}
