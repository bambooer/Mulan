export int counter;

int main() {
    // SAFETY: single-threaded access to the exported counter
    unsafe {
        counter = 5;
        return counter - 5;
    }
}
