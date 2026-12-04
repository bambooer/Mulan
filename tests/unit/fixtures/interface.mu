interface Shape {
    int area() const;
    void scale(int f);
}

class Rect : Shape {
    int w, h;

    Rect(int a, int b) { w = a; h = b; }
    int area() const { return w * h; }
    void scale(int f) { w = w * f; h = h * f; }
}

int main() {
    Rect r = new Rect(2, 3);
    r.scale(2);
    return r.area() - 24;
}
