unit unknown_method;

struct S { int a; }

int main() {
    S s = {1};
    return s.missing();
}
