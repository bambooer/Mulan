struct P {
    int x;
    int y;
}

struct Big {
    int a;
    int b;
    int c;
    int d;
}

enum Color { Red = 1, Green = 2, Blue = 3 }

union U {
    int i;
    float f;
}

extern int c_add(int a, int b);
extern long c_labs(long v);
extern double c_half(double v);
extern usize c_len(char* s);
extern int c_p_sum(P p);
extern Color c_next(Color c);
extern U c_make_u(int i);
extern int printf(char* fmt, ...);
extern void c_sort(int* data, usize n, (void*, void*) => int cmp);
extern int c_read_export();
extern int c_big_sum(Big b);
extern Big c_make_big(int seed);
extern int c_call_mulan_add();
extern unsafe (P, int) => int c_get_cb();
extern unsafe (int) => Big c_get_make();
extern int c_vararg_struct_sum(int n, ...);

export int mulan_add(int a, int b) noexcept { return a + b; }

export int mulan_counter = 7;

int cmp(void* a, void* b) {
    // SAFETY: the C caller passes pointers to int elements (sort contract).
    unsafe {
        int x = *(a as int*);
        int y = *(b as int*);
        return x - y;
    }
}

int main() {
    // SAFETY: every extern call follows the C contract declared above; pointers stay valid.
    unsafe {
        if c_add(20, 22) != 42 { return 1; }
        if c_labs(0 - 5) != 5 { return 2; }
        if c_half(9.0) != 4.5 { return 3; }
        if c_len(c"hello") != 5 { return 4; }
        P p = P(3, 4);
        if c_p_sum(p) != 7 { return 5; }
        if c_next(Color.Red) != Color.Green { return 6; }
        U u = c_make_u(41);
        if u.i != 41 { return 7; }
        if printf(c"%d\n", 42) <= 0 { return 8; }
        int[4] data = {4, 1, 3, 2};
        c_sort(data as int*, 4, cmp);
        if data[0] != 1 { return 9; }
        if data[3] != 4 { return 10; }
        if c_read_export() != 7 { return 11; }
        Big big = Big(1, 2, 3, 4);
        if c_big_sum(big) != 10 { return 12; }
        Big made = c_make_big(10);
        if made.a != 10 { return 13; }
        if made.d != 13 { return 14; }
        if c_call_mulan_add() != 42 { return 15; }
        auto cb = c_get_cb();
        if cb(p, 10) != 17 { return 16; }
        auto make = c_get_make();
        Big made2 = make(20);
        if made2.a != 20 || made2.d != 23 { return 17; }
        P q = P(5, 6);
        if c_vararg_struct_sum(2, p, q) != 18 { return 18; }
    }
    return 0;
}