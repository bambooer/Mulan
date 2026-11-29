int square(int x) {
    return x * x;
}

int main() {
    int[3] r = para { {square(1)} {square(2)} {square(3)} };
    return r[0] + r[1] + r[2] - 14;
}
