use lib;
use ext;

int main() {
    lib.P p = {3};
    if (p.doubled() != 6) { return 1; }
    if (p.ident(7) != 7) { return 2; }
    return 0;
}
