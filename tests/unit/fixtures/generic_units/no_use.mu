use bridge;

int main() {
    if (bridge.ping() != 1) { return 2; }
    Holder<int> h = {5};
    return h.value - 5;
}
