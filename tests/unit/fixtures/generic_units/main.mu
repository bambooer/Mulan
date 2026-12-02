use lib;
use ext;

int main() {
    Holder<int> h = {5};
    if (h.value != 5) { return 1; }
    lib.Holder<int> q = {6};
    if (q.value != 6) { return 2; }
    if (h.twice() != 5) { return 3; }
    return 0;
}
