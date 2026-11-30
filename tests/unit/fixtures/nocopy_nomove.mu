nocopy struct Buf {
    int v;
}

nomove struct Pin {
    int v;
}

int main() {
    Buf a = Buf(1);
    Buf b = move a;
    if b.v != 1 { return 1; }
    b = Buf(2);
    if b.v != 2 { return 2; }

    Pin p = Pin(3);
    Pin q = p;
    if q.v != 3 { return 3; }
    return 0;
}