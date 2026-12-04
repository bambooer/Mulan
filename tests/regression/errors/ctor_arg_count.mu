unit ctor_arg_count;

class C {
    int v;
    C(int x) { v = x; }
}

int main() {
    C c = new C();
    return 0;
}
