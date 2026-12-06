unit member_unsafe_call;

struct Counter {
    int value;

    /// # Safety: the caller must ensure the receiver is live.
    unsafe int raw() const { return value; }
}

int main() {
    Counter counter = {3};
    return counter.raw();
}
