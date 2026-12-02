struct P {
    int x;
    int y;
}

export int add_p(P p) noexcept {
    return p.x + p.y;
}

int main() {
    P p = {1, 2};
    auto f = add_p;
    // SAFETY: f is the C ABI export add_p with a matching signature
    unsafe {
        return f(p) - 3;
    }
}
