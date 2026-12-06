int main() {
    int value = 42;
    String a = f"{value:^7}";
    return (a.length() as int) - 7
         + (a[0] as int) - 32
         + (a[2] as int) - 52
         + (a[6] as int) - 32;
}
