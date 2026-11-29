int triple(int x) {
    return x * 3;
}

struct Ops {
    delegate (int) => int apply;
}

int main() {
    Ops ops = {triple};
    return ops.apply(4) - 12;
}
