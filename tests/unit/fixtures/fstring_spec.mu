int main() {
    int value = 255;
    String a = f"{value:x}";
    String b = f"{value:X}";
    String c = f"{value:o}";
    return (a.length() as int) - 2
         + (b.length() as int) - 2
         + (c.length() as int) - 3
         + ((a.at(0) as int) - 102)
         + ((b.at(0) as int) - 70);
}
