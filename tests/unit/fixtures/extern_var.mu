extern int probe_counter;
extern int read_probe_counter();

int main() {
    // SAFETY: the C helper owns this single-threaded test global.
    unsafe {
        if probe_counter != 17 { return 1; }
        probe_counter = 42;
        if read_probe_counter() != 42 { return 2; }
    }
    return 0;
}
