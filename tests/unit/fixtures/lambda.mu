int apply((int) => int f, int x) {
    return f(x);
}

int main() {
    auto inc = (int x) => x + 1;
    return apply(inc, 1) - 2 + apply((int y) => y * 2, 4) - 8;
}
