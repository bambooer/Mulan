class Pick {
    int value;

    Pick(int x) {
        this.value = x;
    }

    Pick(bool b) {
        this.value = 10;
    }

    int get() {
        return this.value;
    }
}

int main() {
    Pick a = new Pick(7);
    Pick b = new Pick(true);
    return a.get() - 7 + b.get() - 10;
}
