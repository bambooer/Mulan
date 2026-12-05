unit match_const_enum_range;
enum C { A, B, Cc }
int f(C c) {
    match c {
        C.A..C.Cc: { return 1; }
        else: { return 0; }
    }
}
int main() { return f(C.A); }

