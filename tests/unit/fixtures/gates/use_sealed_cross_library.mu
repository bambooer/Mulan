use libx.sealed_shape;

class Bad : SealedShape {
    int area() const { return 1; }
}

int main() { return 0; }
