struct Point {
    int x, y;

    int sum() const {
        return x + y;
    }

    int add(int d) {
        return x + y + d;
    }

    void bump() {
        x = x + 1;
    }

    int first() {
        return this.x;
    }
}

int main() {
    Point p = {1, 2};
    p.bump();
    return p.sum() + p.add(3) + p.first() - 13;
}
