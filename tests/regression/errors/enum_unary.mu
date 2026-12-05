unit enum_unary;

enum Color { Red, Green }

int main() {
    Color c = ~Color.Red;
    return 0;
}
