extern int abs(int x);

int main() {
    // SAFETY: abs has no preconditions beyond an integer argument
    unsafe {
        return abs(-5) - 5;
    }
}
