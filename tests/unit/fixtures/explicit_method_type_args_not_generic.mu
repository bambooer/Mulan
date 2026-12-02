struct S {
    int base;

    int plain() const { return this.base; }
}

int main() {
    S s = {3};
    return s.plain<int>(1);
}
