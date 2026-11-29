interface Add {
    int add(int x);
}

interface Mul {
    int mul(int x);
}

class Calc : Add, Mul {
    int base;

    Calc(int b) {
        this.base = b;
    }

    int add(int x) {
        return this.base + x;
    }

    int mul(int x) {
        return this.base * x;
    }
}

int combine<T: Add & Mul>(T value, int x) {
    return value.add(x) + value.mul(x);
}

int twice<T: int | long>(T x) {
    return x * 2;
}

int main() {
    Calc calc = new Calc(3);
    return combine(calc, 2) - 11 + twice(4) - 8;
}
