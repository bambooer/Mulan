void bump(ref int x) {
    x = x + 1;
}

int read(const ref int x) {
    return x;
}

struct Counter {
    int step;

    void add(ref int x) {
        x = x + step;
    }
}

int main() {
    int a = 1;
    bump(a);
    if a != 2 { return 1; }
    if read(a) != 2 { return 2; }

    Counter c = Counter(3);
    c.add(a);
    if a != 5 { return 3; }
    return 0;
}