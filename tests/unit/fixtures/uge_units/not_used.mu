use lib;
use bridge;

int main() {
    if (bridge.ping() != 1) { return 2; }
    auto h = lib.make_holder(5);
    return h.answer();
}
