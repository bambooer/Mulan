unit too_many_initializers;

struct S { int a; }

int main() {
    S s = {1, 2};
    return s.a;
}
