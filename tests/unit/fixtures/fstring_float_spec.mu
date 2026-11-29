int main() {
    double value = 1.5;
    String a = f"{value:.2f}";
    String b = f"{value:6.2f}";
    return (a.length() as int) - 4
         + (b.length() as int) - 6
         + (a.at(3) as int) - 48;
}
