class C {
    int v;
    C(int x) { v = x; }

    void run() {
        para {
            { v = v + 1; }
            { v = v + 1; }
        }
    }
}

int main() {
    C c = new C(0);
    return 0;
}