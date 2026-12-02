struct Holder<T> {
    T value;
}

extend Holder<T, U> {
    T get() const { return this.value; }
}

int main() {
    return 0;
}
