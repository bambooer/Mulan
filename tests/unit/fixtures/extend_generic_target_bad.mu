struct Plain {
    int v;
}

extend Plain<T> {
    T id<T>(T x) const { return x; }
}

int main() {
    return 0;
}
