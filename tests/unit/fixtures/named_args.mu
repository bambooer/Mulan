struct Point {
    int x;
    int y;
}

class Box {
    int width;
    int height;

    Box(int w, int h) {
        this.width = w;
        this.height = h;
    }

    int area() {
        return this.width * this.height;
    }
}

int main() {
    Point p = Point(y = 4, x = 3);
    Box b = new Box(h = 5, w = 2);
    return p.x + p.y + b.area() - 17;
}
