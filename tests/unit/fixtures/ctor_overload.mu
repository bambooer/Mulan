class Pair {
    int x;
    int y;

    Pair(int a) {
        this.x = a;
        this.y = 0;
    }

    Pair(int a, int b) {
        this.x = a;
        this.y = b;
    }

    int sum() {
        return this.x + this.y;
    }
}

int main() {
    Pair one = new Pair(3);
    Pair two = new Pair(1, 2);
    return one.sum() - 3 + two.sum() - 3;
}
