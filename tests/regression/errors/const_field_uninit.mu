unit const_field_uninit;

struct S {
    const int x;
}

int main() {
    S s = {};
    return 0;
}
