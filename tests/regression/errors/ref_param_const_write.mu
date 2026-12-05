unit ref_param_const_write;

struct P {
    int x;
}

void f(const ref P p) {
    p.x = 3;
}

int main() {
    P a = {1};
    f(a);
    return 0;
}
