class C {
    int value;

    C(int v) {
        this.value = v;
    }
}

int main() {
    C[] items = new C[2];
    items[0] = new C(1);
    items[1] = new C(2);
    return 0;
}
