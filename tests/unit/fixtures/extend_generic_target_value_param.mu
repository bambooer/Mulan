struct Buf<T, N: isize> {
    T[N] data;
}

extend Buf<T, N> {
    T first() const { return this.data[0]; }
}

int main() {
    return 0;
}
