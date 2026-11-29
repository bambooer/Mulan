struct Counter {
private:
    int v;

public:
    Counter(int x) {
        v = x;
    }

    int get() const {
        return v;
    }

    void inc() {
        v = v + 1;
    }
}

int main() {
    Counter c = Counter(3);
    c.inc();
    return c.get() - 4;
}
