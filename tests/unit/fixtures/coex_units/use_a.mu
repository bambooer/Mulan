use lib;
use ext_a;

int main() {
    lib.P p = {3};
    if (p.tag() != 1) { return 1; }
    return 0;
}
