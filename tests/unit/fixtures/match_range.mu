int classify(int x) {
    match x {
        0..10: { return 1; }
        10..=20: { return 2; }
        else: { return 3; }
    }
}

int main() {
    if classify(5) != 1 { return 1; }
    if classify(10) != 2 { return 2; }
    if classify(20) != 2 { return 3; }
    if classify(21) != 3 { return 4; }
    return 0;
}