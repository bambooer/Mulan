unit field_init_type;

struct S { int a; }

int main() {
    S s = { "text" };
    return s.a;
}
