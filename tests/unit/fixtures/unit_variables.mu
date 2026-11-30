unsafe int counter;

int main() {
    // SAFETY: single-threaded test global
    unsafe {
        counter = 5;
        if counter != 5 { return 1; }
        counter += 1;
        counter++;
        if counter != 7 { return 2; }
        counter -= 2;
        return counter - 5;
    }
}