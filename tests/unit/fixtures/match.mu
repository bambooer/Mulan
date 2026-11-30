enum Color { Red, Green, Blue }

int score(Color c) {
    match c {
        Color.Red: { return 1; }
        Color.Green: { return 2; }
        Color.Blue: { return 3; }
    }
}

int kind(int x) {
    match x {
        0: { return 10; }
        1: { return 11; }
        else: { return 12; }
    }
}

int main() {
    return score(Color.Green) + kind(0) + kind(9) - 24;
}
