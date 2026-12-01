use globals;

int main() {
    if (globals.LIMIT != 10) { return 1; }
    if (LIMIT != 10) { return 2; }
    // SAFETY: this fixture runs single-threaded and does not alias counter
    unsafe {
        globals.counter = 5;
        if (globals.counter != 5) { return 3; }
        if (counter != 5) { return 4; }
        globals.counter = globals.counter + 1;
        if (counter != 6) { return 5; }
    }
    return 0;
}
