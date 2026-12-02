struct S {
    int v;
}

int may_throw() {
    return 0;
}

void f(ref S b) {
    S x = move b;
    b = S(x.v);
    int y = may_throw();
    b = S(x.v + y);
}

int main() {
    S s = S(1);
    f(s);
    return s.v - 1;
}
