use global_a;
use global_b;

int main() {
    if (global_a.a_set(1) != 1) { return 1; }
    if (global_b.b_set(2) != 2) { return 2; }
    // SAFETY: this fixture runs single-threaded and does not alias either counter
    unsafe {
        if (global_a.counter != 1) { return 3; }
        if (global_b.counter != 2) { return 4; }
        global_a.counter = 10;
        global_b.counter = 20;
        if (global_a.counter != 10) { return 5; }
        if (global_b.counter != 20) { return 6; }
    }
    if (global_a.a_set(0) != 0) { return 7; }
    if (global_b.b_set(0) != 0) { return 8; }
    return 0;
}
