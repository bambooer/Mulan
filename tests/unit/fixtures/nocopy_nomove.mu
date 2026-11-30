nocopy struct Buf {
    int v;
}

nomove struct Pin {
    int v;
}

void consume(Buf value) { }

Buf make(Buf value) { return move value; }

int main() {
    Buf a = Buf(1);
    Buf b = move a;
    if b.v != 1 { return 1; }
    b = Buf(2);
    if b.v != 2 { return 2; }

    Buf c = Buf(3);
    consume(move c);
    Buf d = make(Buf(4));
    if d.v != 4 { return 4; }

    Pin p = Pin(3);
    Pin q = p;
    if q.v != 3 { return 3; }
    return 0;
}