unit move_twice;

nocopy struct V { int x; }

int main() {
    V a = {1};
    V b = move a;
    V c = move a;
    return b.x + c.x;
}
