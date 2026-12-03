unit copy_nocopy;

nocopy struct V { int x; }

int main() {
    V a = {1};
    V b = a;
    return b.x;
}
