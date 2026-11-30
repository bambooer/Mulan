struct S {
    int a;
    int b;
}

unsafe S g;
unsafe int[3] arr;

int main() {
    // SAFETY: single-threaded test globals
    unsafe {
        g.a = 1;
        g.b = 2;
        if g.a + g.b != 3 { return 1; }

        arr[1] = 5;
        if arr[1] != 5 { return 2; }

        int* p = &g.b;
        *p = 7;
        if g.b != 7 { return 3; }
    }
    return 0;
}