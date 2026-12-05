unit enum_cmp_int;

enum Color { Red, Green }

int main() {
    Color c = Color.Green;
    if c < 1 { return 1; }
    return 0;
}
