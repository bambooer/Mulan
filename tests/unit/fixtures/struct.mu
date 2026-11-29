struct Point {
    int x, y;
}

int main() {
    Point p = {1, 2};
    Point q = {0};
    p.x = p.x + q.y;
    return p.x + p.y - 3 + (offsetof(Point, y) as int) - 4;
}
