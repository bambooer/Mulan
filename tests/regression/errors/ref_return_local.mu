unit ref_return_local;

ref int bad() {
    int a = 1;
    return a;
}

int main() {
    bad() = 2;
    return 0;
}
