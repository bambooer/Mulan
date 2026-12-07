int main() {
    ulong value = 18446744073709551615UL;
    String text = f"{value}";
    if (text != "18446744073709551615") {
        return 1;
    }
    return 0;
}
