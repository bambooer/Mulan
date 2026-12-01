public unit;

public unsafe int counter;

public int a_set(int v) {
    // SAFETY: this fixture runs single-threaded and does not alias counter
    unsafe {
        counter = v;
        return counter;
    }
}
