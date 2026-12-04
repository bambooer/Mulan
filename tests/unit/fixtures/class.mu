class Point {
    int x, y;

    Point(int a, int b) {
        x = a;
        y = b;
    }

    int sum() const {
        return x + y;
    }

    void setX(int v) {
        x = v;
    }
}

int main() {
    Point p = new Point(3, 4);
    int s = p.sum();
    p.x = 10;
    p.setX(11);
    return s - 7 + p.x - 11 + (sizeof(Point) as int) - 8;
}
