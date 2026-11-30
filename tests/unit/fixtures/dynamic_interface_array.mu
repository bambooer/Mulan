interface I {
    int f() const;
}

class C : I {
    int v;
    int* flag;

    C(int x, int* f) {
        v = x;
        flag = f;
    }
    ~C() {
        // SAFETY: flag points at a live caller local
        unsafe { *flag = *flag + 1; }
    }
    int f() const { return v; }
}

int helper(int* flag) {
    C a = new C(1, flag);
    C b = new C(2, flag);
    I[] xs = new I[2];
    xs[0] = a;
    xs[1] = b;
    if xs[0].f() + xs[1].f() != 3 { return 10; }
    return 0;
}

int main() {
    int flag = 0;
    int status = helper(&flag);
    if status != 0 { return status; }
    return flag - 2;
}