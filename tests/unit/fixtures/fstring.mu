int main() {
    int x = 42;
    bool ok = true;
    String name = "mu";
    String s = f"x={x}, ok={ok}, name={name}!";
    String braces = f"{{{x}}}";
    return (s.length() as int) - 23 + (braces.length() as int) - 4;
}
