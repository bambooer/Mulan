interface Getter {
    int get();
}

class IntBox : Getter {
    int value;

    IntBox(int v) {
        this.value = v;
    }

    int get() {
        return this.value;
    }
}

int read(Getter g) {
    return g.get();
}

int main() {
    IntBox box = new IntBox(9);
    Getter g = box;
    return read(g) - 9;
}
