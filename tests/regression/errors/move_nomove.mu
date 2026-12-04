unit move_nomove;

nomove struct V { int x; }

int main() {
    V a = {1};
    V b = move a;
    return b.x;
}
