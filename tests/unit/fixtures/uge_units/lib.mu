public unit;

public struct Holder<T> {
    T value;
}

public Holder<int> make_holder(int v) {
    Holder<int> h = {v};
    return h;
}
