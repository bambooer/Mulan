struct S {
    int v;

    int get() const { return v; }
}

int main() {
    S a = S(1);
    S b = move a;
    return a.get() + b.v - 2;
}
