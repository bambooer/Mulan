unit param_const_assign;

int f(const int x) {
    x = 3;
    return x;
}

int main() {
    return f(1);
}
