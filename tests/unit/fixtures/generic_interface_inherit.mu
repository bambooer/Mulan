interface Base<T> {
    T get();
}

interface Named<T> : Base<T> {
    String name();
}

class Item : Named<int> {
    int value;

    Item(int v) {
        this.value = v;
    }

    int get() {
        return this.value;
    }

    String name() {
        return "item";
    }
}

int read(dynamic Named<int> n) {
    return n.get() + (n.name().length() as int);
}

int main() {
    Item item = new Item(7);
    dynamic Named<int> n = item;
    return read(n) - 11;
}
