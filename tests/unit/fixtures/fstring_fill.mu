int main() {
    int value = 42;
    String a = f"{value:*<7}";
    String b = f"{value:*>7}";
    String c = f"{value:*^7}";
    return (a.length() as int) - 7
         + (b.length() as int) - 7
         + (c.length() as int) - 7
         + (a.at(6) as int) - 42
         + (b.at(0) as int) - 42
         + (c.at(3) as int) - 50;
}
