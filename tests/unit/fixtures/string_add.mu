int main() {
    String a = "ab";
    String b = "cd";
    String c = a + b;
    return (c.length() as int) - 4 + (c.at(2) as int) - 99;
}
