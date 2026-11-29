class Point {
    int x;
    int y;

    Point(int a, int b) {
        this.x = a;
        this.y = b;
    }

    int sum() {
        return this.x + this.y;
    }
}

int main() {
    Point p = new Point(3, 4);
    Point q = new Point(b = 6, a = 1);
    return p.sum() + q.sum() - 14;
}
