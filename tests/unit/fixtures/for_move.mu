class C {
    int v;

    C(int x) { v = x; }
    int get() const { return v; }
}

struct Box {
    C[2] data;

    int length() const { return 2; }
    ref C operator[](isize i) { return data[i]; }
}

int main() {
    C[2] a = {new C(1), new C(2)};
    int sum = 0;
    for move x in a { sum = sum + x.get(); }
    if sum != 3 { return 1; }

    Box b = {{new C(1), new C(2)}};
    int boxsum = 0;
    for move x in b { boxsum = boxsum + x.get(); }
    if boxsum != 3 { return 3; }

    int[2] values = {4, 5};
    int total = 0;
    for move x in values { total = total + x; }
    if total != 9 { return 2; }
    return 0;
}