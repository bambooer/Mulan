int main() {
    int value = 42;
    String a = f"{value:^7}";
    return (a.length() as int) - 7
         + (a.at(0) as int) - 32
         + (a.at(2) as int) - 52
         + (a.at(6) as int) - 32;
}
