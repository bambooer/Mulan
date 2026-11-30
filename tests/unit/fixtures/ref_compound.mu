struct Buf {
    int a;

    ref int operator[](isize i) { return a; }
    ref int get() { return a; }
}

int main() {
    Buf b = Buf(1);
    b[0] += 2;
    if b.a != 3 { return 1; }
    b.get() += 3;
    if b.a != 6 { return 2; }
    b.get() = 10;
    if b.a != 10 { return 3; }
    return 0;
}