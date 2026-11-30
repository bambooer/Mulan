int main() {
    String a = "hi";
    String b = "hi";
    String c = "ho";
    if a == b == false { return 1; }
    if a != b { return 2; }
    if a == c { return 3; }
    if a != c == false { return 4; }
    String d = "x";
    d += "y";
    if d != "xy" { return 5; }
    return 0;
}