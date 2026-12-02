struct S {
    int v;
}

int main() {
    S a = S(1);
    if a.v > 0 {
        S b = move a;
        b.v = b.v;
    }
    return a.v;
}
