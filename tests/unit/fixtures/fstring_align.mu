int main() {
    int value = 42;
    String a = f"{value:<5}";
    String b = f"{value:>5}";
    return (a.length() as int) - 5
         + (b.length() as int) - 5
         + (a[4] as int) - 32
         + (b[0] as int) - 32;
}
