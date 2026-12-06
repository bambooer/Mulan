unit member_unsafe_iface;

interface I {
    int value() const;
}

struct Counter : I {
    int stored;

    /// # Safety: the caller must ensure the receiver is live.
    unsafe int value() const { return stored; }
}

int main() { return 0; }
