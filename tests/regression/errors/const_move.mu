unit const_move;

nocopy struct V { int x; }

int main() {
    const V a = {1};
    V b = move a;
    return b.x;
}
