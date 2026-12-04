unit static_subscript;

struct S {
    int v;
    static int operator[](S a, isize i) { return a.v; }
}

int main() {
    S s = {1};
    return s[0];
}
