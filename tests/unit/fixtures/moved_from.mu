struct S {
    int v;
}

int main() {
    S a = S(1);
    S b = move a;
    a = S(2);
    if a.v != 2 { return 1; }
    if b.v != 1 { return 2; }
    return 0;
}