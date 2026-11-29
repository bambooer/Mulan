struct P {
    int x, y;

    int sum() const {
        return x + y;
    }
}

int main() {
    P p = {3, 4};
    P* q = &p;
    // SAFETY: q points at p, which stays alive for these accesses
    unsafe {
        q->x = q->x + 1;
        return q->sum() + q[0].y - 12;
    }
}
