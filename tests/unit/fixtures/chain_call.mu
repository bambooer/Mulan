class Counter {
    int value;

    Counter(int v) {
        this.value = v;
    }

    Counter next() {
        return Counter(this.value + 1);
    }

    int get() {
        return this.value;
    }
}

Counter base() {
    return Counter(4);
}

int main() {
    return base().next().get() - 5;
}
