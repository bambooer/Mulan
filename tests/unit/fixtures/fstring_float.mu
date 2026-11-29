int main() {
    double value = 1.5;
    String a = f"{value}";
    String b = f"{value:e}";
    return (a.length() as int) - 8 + (b.at(0) as int) - 49;
}
