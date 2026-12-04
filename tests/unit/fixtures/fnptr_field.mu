int triple(int x) {
    return x * 3;
}

struct Ops {
    (int) => int apply;
}

class Box {
    (int) => int apply;

    Box((int) => int f) {
        this.apply = f;
    }
}

int main() {
    Ops ops = {triple};
    Box box = new Box(triple);
    return ops.apply(2) - 6 + box.apply(3) - 9;
}
