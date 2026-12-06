unit member_unsafe;

struct Counter {
    int value;

    /// # Safety: the caller must ensure the receiver is live.
    unsafe int raw() const { return value; }

    /// # Safety: no preconditions.
    static unsafe int make() { return 2; }

    /// # Safety: p must point at a live int.
    unsafe int read(int* p) const {
        // SAFETY: the caller guarantees p is valid.
        unsafe { return *p; }
    }
}

int main() {
    Counter counter = {3};
    int value = 4;
    // SAFETY: counter is live, value is live, and the method contracts hold.
    unsafe {
        return counter.raw() + Counter.make() + counter.read(&value) - 9;
    }
}
