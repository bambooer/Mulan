extern int _commode;

int main() {
    // SAFETY: reading and rewriting the CRT global _commode is side-effect free here
    unsafe {
        int v = _commode;
        _commode = v;
    }
    return 0;
}
