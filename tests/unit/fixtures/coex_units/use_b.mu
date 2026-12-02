use lib;
use ext_b;

int main() {
    lib.P p = {3};
    if (p.tag() != 2) { return 2; }
    return 0;
}
