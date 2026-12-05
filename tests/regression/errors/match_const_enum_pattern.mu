unit match_const_enum_pattern;
enum C { A, B }
int f(C c) {
    match c {
        0: { return 1; }
        C.B: { return 2; }
    }
}
int main() { return f(C.A); }

