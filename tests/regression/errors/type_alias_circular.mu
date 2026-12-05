unit type_alias_circular;

type A = B;
type B = C;
type C = A;

int main() {
    A x = 0;
    return x;
}
