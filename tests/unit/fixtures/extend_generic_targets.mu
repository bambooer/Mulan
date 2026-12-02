struct Holder<T> {
    T value;
}

class Cell<T> {
    T v;

    Cell(T x) { v = x; }

    T get() const { return v; }
}

extend Holder<T> {
    T get() const {
        return this.value;
    }

    U map<U>((T) => U f) const {
        return f(this.value);
    }
}

extend Cell<T> {
    T peek() const {
        return this.get();
    }

    U transform<U>((T) => U f) const {
        return f(this.get());
    }
}

int square(int x) {
    return x * x;
}

int main() {
    Holder<int> h = {5};
    if (h.get() != 5) { return 1; }
    if (h.map(square) != 25) { return 2; }
    Holder<long> hl = {7L};
    if ((hl.get() as int) != 7) { return 3; }
    Cell<int> c = Cell<int>(6);
    if (c.peek() != 6) { return 4; }
    if (c.transform(square) != 36) { return 5; }
    return 0;
}
