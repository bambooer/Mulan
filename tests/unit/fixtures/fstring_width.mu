int main() {
    int value = 42;
    String a = f"{value:04}";
    String b = f"{value:4}";
    return (a.length() as int) - 4
         + (b.length() as int) - 4
         + (a.at(0) as int) - 48;
}
