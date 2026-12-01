use std.mem;

int main() {
    // SAFETY: the block is checked for null and freed exactly once, then never used.
    unsafe {
        int* p = mu_alloc(16) as int*;
        if p == null { return 1; }
        *p = 42;
        int v = *p;
        mu_free(p as void*);
        return v - 42;
    }
}