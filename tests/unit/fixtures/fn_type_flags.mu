/// # Safety: the caller passes an integer; the function has no other preconditions.
unsafe int inc(int x) {
    return x + 1;
}

int apply_unsafe(unsafe (int) => int f, int x) {
    // SAFETY: caller supplies a valid unsafe function value
    unsafe {
        return f(x);
    }
}

int main() {
    return apply_unsafe(inc, 1) - 2;
}
