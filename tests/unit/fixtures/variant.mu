variant V {
    A;
    B int;
    Pair int, int;
}

int main() {
    V a = V.A;
    V b = V.B(3);
    V c = V.Pair(1, 2);
    return (sizeof(V) as int) - 12 + (alignof(V) as int) - 4;
}
