int add(int a, int b) {
    return a + b;
}

int apply((int, int) => int f, int x, int y) {
    return f(x, y);
}

int main() {
    return apply(add, 4, 5) - 9;
}
