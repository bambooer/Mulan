unit match_const_enum_missing;

enum Color { Red, Green, Blue }

int main() {
    Color c = Color.Red;
    int x = match c {
        Color.Red: 1;
        Color.Blue: 2;
    };
    return 0;
}
