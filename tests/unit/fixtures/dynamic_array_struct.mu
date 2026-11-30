nocopy nomove struct S {
    int* flag;

    ~S() {
        // SAFETY: flag points at a live caller local
        unsafe {
            *flag = *flag + 1;
        }
    }
}

int consume(int* flag) {
    S[] items = new S[2];
    items[0] = {flag};
    items[1] = {flag};
    return 0;
}

int main() {
    int flag = 0;
    consume(&flag);
    return flag - 2;
}
