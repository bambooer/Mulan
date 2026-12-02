use lib;
use ext_b;

int main() {
    lib.P p = {3};
    if (p.ident(7) != 7) { return 1; }
    return 0;
}
