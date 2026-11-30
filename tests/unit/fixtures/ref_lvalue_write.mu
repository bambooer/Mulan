ref int first(ref int x) {
    return x;
}

struct Buf {
    int a;
    int b;

    ref int operator[](isize i) {
        if i == 0 { return a; }
        return b;
    }
}

int main() {
    int x = 1;
    first(x) = 4;
    if x != 4 { return 1; }

    Buf buf = Buf(1, 2);
    if buf[0] != 1 { return 2; }
    buf[0] = 7;
    if buf.a != 7 { return 3; }
    buf[1] = 9;
    if buf.b != 9 { return 4; }
    if buf[1] != 9 { return 5; }
    return 0;
}