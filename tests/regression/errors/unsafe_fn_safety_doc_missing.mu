unit unsafe_fn_safety_doc_missing;

unsafe int inc(int x) {
    return x + 1;
}

int main() {
    // SAFETY: the call supplies a plain integer.
    unsafe {
        return inc(1) - 2;
    }
}
