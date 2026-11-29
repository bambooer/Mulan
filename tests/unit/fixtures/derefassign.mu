int main() {
    int x = 1;
    int* p = &x;
    int** pp = &p;
    // SAFETY: p and pp point at live locals
    unsafe {
        *p = 5;
        **pp = *p + 1;
        return x - 6;
    }
}
