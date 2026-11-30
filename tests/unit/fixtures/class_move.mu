class C {
    int* flag;

    C(int* f) { flag = f; }
    ~C() {
        // SAFETY: flag points at a live caller local
        unsafe { *flag = *flag + 1; }
    }
}

int move_init(int* f) {
    C a = new C(f);
    C b = move a;
    return 0;
}

int move_assign(int* f) {
    C a = new C(f);
    C b = null;
    b = move a;
    return 0;
}

int main() {
    int flag = 0;
    move_init(&flag);
    if flag != 1 { return 1; }

    flag = 0;
    move_assign(&flag);
    if flag != 1 { return 2; }
    return 0;
}