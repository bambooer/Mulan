sealed interface A {
    int f() const;
}

interface B : A {
    int g() const;
}

int main() { return 0; }