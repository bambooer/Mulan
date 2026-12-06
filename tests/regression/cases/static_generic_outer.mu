unit static_generic_outer;

struct Box<T> {
    T value;
    Box(T v) { value = v; }
    static Box<T> of(T value) { return Box<T>(value); }
    static U convert<U>(T value) { return value as U; }
}

int main() {
    Box<int> b = Box<int>.of(7);
    long c = Box<int>.convert<long>(8);
    return (b.value - 7) + ((c as int) - 8);
}
