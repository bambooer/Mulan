use shared_a;
use shared_b;

int main() {
    if (shared_a.SHARED != 1) { return 1; }
    if (shared_b.SHARED != 2) { return 2; }
    return 0;
}
