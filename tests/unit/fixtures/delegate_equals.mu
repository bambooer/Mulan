int triple(int x) {
    return x * 3;
}

int main() {
    delegate (int) => int a = triple;
    delegate (int) => int b = triple;
    delegate (int) => int n = null;
    int same = 1 if a == b else 0;
    int different = 1 if a != n else 0;
    return same + different - 2;
}
