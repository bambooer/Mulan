unit main;

use lib;

int main() {
    lib.S s = lib.make();
    return s.hidden;
}
