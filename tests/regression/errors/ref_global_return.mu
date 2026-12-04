unit ref_global_return;

unsafe int g;

ref int f() {
    // SAFETY: reading the test global.
    unsafe { return g; }
}

int main() {
    return f();
}
