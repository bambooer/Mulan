struct Box<T> {
    T value;
}

struct Pair<A, B> {
    A first;
    B second;
}

int main() {
    Box<int> b = {5};
    Box<long> l = {7};
    Pair<int, int> p = {1, 2};
    Box<Box<int>> n = {{9}};
    return b.value + (l.value as int) + p.first + p.second + n.value.value - 24;
}
