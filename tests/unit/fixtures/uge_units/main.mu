use lib;
use ext;

int main() {
    auto h = lib.make_holder(5);
    if (h.answer() != 42) { return 1; }
    if (h.id(9) != 9) { return 2; }
    return 0;
}
