unit class_no_ctor;

// A class without a user constructor gets a synthesized zero-argument constructor only;
// passing arguments does not match any constructor.

class C { int v; }

int main() {
    C c = new C(1);
    return 0;
}
