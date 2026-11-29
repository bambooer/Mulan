int main() {
    int a = 0;
    int b = 0;
    para {
        { a = 1; }
        { b = 2; }
    }
    return a + b - 3;
}
