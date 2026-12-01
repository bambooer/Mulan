interface I {
    int get() const;
}

struct S {
    int v;
}

extend S {
    int get() const {
        return this.v;
    }
}

extend S with I;

int main() {
    return 0;
}
