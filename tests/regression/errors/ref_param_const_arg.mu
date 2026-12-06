unit ref_param_const_arg;

struct P {
    int x;
}

void f(ref P p) {
    p.x = 3;
}

int main() {
    const P a = {1};
    f(a);
    return 0;
}
