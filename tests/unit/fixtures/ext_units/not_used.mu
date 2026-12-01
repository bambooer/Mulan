use lib;
use bridge;

int main() {
    if (bridge.ping() != 1) { return 2; }
    lib.P p = {3};
    return p.doubled();
}
