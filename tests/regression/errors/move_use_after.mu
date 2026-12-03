unit move_use_after;

nocopy struct V { int x; }

int main() {
    V a = {1};
    V b = move a;
    return a.x;
}
