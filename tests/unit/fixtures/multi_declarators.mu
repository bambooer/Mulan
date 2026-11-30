int main() {
    int a = 1, b = 2;
    if a + b != 3 { return 1; }

    int count = 0;
    for (int i = 0, j = 3; i < j; i = i + 1) {
        count = count + 1;
    }
    if count != 3 { return 2; }
    return 0;
}