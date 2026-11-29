interface Cloneable {
    Self clone();
    int id();
}

class Item : Cloneable {
    int value;

    Item(int v) {
        this.value = v;
    }

    Item clone() {
        return new Item(this.value);
    }

    int id() {
        return this.value;
    }
}

int read(Cloneable item) {
    return item.id();
}

int main() {
    Item item = new Item(6);
    Cloneable view = item;
    return read(view) - 6;
}
