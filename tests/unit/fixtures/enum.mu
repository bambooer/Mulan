enum Color { Red, Green = 3, Blue }

int main() {
    Color c = Color.Green;
    Color d = Color.Blue;
    Color e = 3 as Color;
    if (c == d) { return 1; }
    if (e != Color.Green) { return 2; }
    return (c as int) - 3 + (d as int) - 4;
}
