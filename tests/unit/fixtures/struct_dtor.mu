nocopy nomove struct Guard {
    int* flag;

    ~Guard() {
        // SAFETY: flag points at a live caller local
        unsafe {
            *flag = *flag + 1;
        }
    }
}

int helper(int* f) {
    Guard g = {f};
    return 0;
}

int main() {
    int flag = 0;
    helper(&flag);
    return flag - 1;
}
