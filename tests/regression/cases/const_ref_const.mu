unit const_ref_const;

struct P { int x; }

int read(const ref P p) { return p.x; }

int main() {
    const P a = {1};
    return read(a) - 1;
}
