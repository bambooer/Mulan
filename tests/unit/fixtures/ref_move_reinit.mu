struct Box {
    int v;
}

void swap_in(ref Box b) {
    Box taken = move b;
    b = Box(taken.v + 1);
}

int main() {
    Box b = {1};
    swap_in(b);
    return b.v - 2;
}
