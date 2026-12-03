unit duplicate_field;

struct S {
    int a;
    int a;
}

int main() {
    S s = {};
    return 0;
}
