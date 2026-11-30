int classify(int x) {
    match x {
        1 if false: { return 10; }
        1: { return 11; }
        0..10 if x > 5: { return 12; }
        else: { return 13; }
    }
}

int main() {
    if classify(1) != 11 { return 1; }
    if classify(7) != 12 { return 2; }
    if classify(20) != 13 { return 3; }
    return 0;
}