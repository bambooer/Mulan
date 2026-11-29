int sum_odd(int n) {
    int s = 0;
    for (int i = 0; i < n; i = i + 1) {
        if (i > 8) { break; }
        if (i % 2 == 0) { continue; }
        s = s + i;
    }
    return s;
}

int main() {
    return sum_odd(20) - 16;
}
