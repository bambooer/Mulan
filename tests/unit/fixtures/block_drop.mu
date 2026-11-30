nocopy nomove struct Guard {
    int* flag;

    ~Guard() {
        // SAFETY: flag points at a live caller local
        unsafe {
            *flag = *flag + 1;
        }
    }
}

int main() {
    int flag = 0;
    {
        Guard g = {&flag};
    }
    flag = 7;
    return flag - 7;
}
