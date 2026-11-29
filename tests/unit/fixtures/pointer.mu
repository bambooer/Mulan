int main() {
    int x = 7;
    int* p = &x;
    // SAFETY: p points at x, and x stays alive for this access
    unsafe {
        return *p - 7;
    }
}
