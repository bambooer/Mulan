use lib;
use ext;

int main() {
    lib.P p = {3};
    if (p.doubled() != 6) { return 1; }
    return 0;
}
