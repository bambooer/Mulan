use std.option;

struct S {
    int base;

    U make<U>(U x) const {
        return x;
    }
}

extend S {
    U echo<U>(U x) const {
        return x;
    }
}

int double_it(int x) {
    return x * 2;
}

int main() {
    S s = {3};
    if (s.make<int>(7) != 7) { return 1; }
    if (s.echo<int>(8) != 8) { return 2; }
    Option<int> o = Some(5);
    Option<int> mapped = o.map<int>(double_it);
    match mapped {
        Some(v): { if (v != 10) { return 3; } }
        None: { return 5; }
    }
    if (not (1 < 2)) { return 4; }
    return 0;
}
