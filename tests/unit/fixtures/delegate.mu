int triple(int x) {
    return x * 3;
}

int apply(delegate (int) => int f, int x) {
    return f(x);
}

int main() {
    delegate (int) => int d = triple;
    return apply(triple, 4) - 12 + d(2) - 6;
}
