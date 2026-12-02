use lib;
use ext_a;
use ext_b;

int main() {
    lib.P p = {3};
    return p.ident(7);
}
