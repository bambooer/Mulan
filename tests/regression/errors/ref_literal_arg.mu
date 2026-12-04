unit ref_literal_arg;

void f(ref int x) { x = 1; }

int main() {
    f(1);
    return 0;
}
