unsafe int counter;

int main() {
    // SAFETY: single-threaded test global
    unsafe {
        counter = 5;
        if counter != 5 { return 1; }
        counter = counter + 1;
        return counter - 6;
    }
}