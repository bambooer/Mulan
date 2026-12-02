struct Box {
    int v;
}

void steal(ref Box b) {
    Box taken = move b;
    taken.v = taken.v + 1;
}

int main() {
    Box b = {1};
    steal(b);
    return b.v;
}
