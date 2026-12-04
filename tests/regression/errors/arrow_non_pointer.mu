unit arrow_non_pointer;

struct S { int a; }

int main() {
    S s = {1};
    return s->a;
}
