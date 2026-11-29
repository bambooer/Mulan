struct Point {
    int x, y;

    Point(int a, int b) {
        x = a;
        y = b;
    }

    int sum() const {
        return x + y;
    }
}

struct Pair {
    int a, b;
}

int main() {
    Point p = Point(4, 5);
    Pair q = Pair(1);
    return p.sum() + q.a + q.b - 10;
}
