struct P { int x; }

int main() {
    int i = 0;
    i++;
    ++i;
    i += 2;
    i -= 1;
    P p = {5};
    p.x *= 3;
    ++p.x;
    int* q = &i; // SAFETY: i is alive here
    unsafe { *q += 1; }
    return i - 4 + p.x - 16;
}
