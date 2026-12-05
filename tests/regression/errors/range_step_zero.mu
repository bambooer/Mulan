unit range_step_zero;

int main() {
    int n = 0;
    for i in 0..10 step 0 {
        n += i;
    }
    return n;
}
