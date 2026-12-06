unit string_api;

// std.string high-level API: substr/split/trim/to_ascii_lower/StringBuilder and the
// derived String comparisons.

int main() {
    String s = "  Hello World  ";
    String t = s.trim();
    if t != "Hello World" { return 1; }

    String lower = t.to_ascii_lower();
    if lower != "hello world" { return 2; }

    String sub = lower.substr(0, 5);
    if sub != "hello" { return 3; }
    if sub.length() != 5 { return 4; }
    if lower.substr(-5 as isize, 100 as isize) != lower { return 5; }

    String[] parts = lower.split(" ");
    if parts.length() != 2 { return 6; }
    if parts[0] != "hello" or parts[1] != "world" { return 7; }

    String[] whole = lower.split("");
    if whole.length() != 1 or whole[0] != lower { return 8; }

    byte[] raw = {104, 105};
    String from = String.from_bytes(raw);
    if from != "hi" { return 16; }
    if String.from_bytes(raw) != "hi" { return 18; }
    byte[] none = {};
    String empty = String.from_bytes(none);
    if empty != "" { return 17; }

    StringBuilder builder = StringBuilder.with_capacity(4);
    builder.append("ab");
    builder.append_char('c');
    builder.append(sub);
    String built = builder.to_string();
    if built != "abchello" { return 9; }
    if builder.length() != 8 { return 10; }

    // Uppercase sorts before lowercase, so "Hello..." < "hello...".
    if not (t < lower) { return 11; }
    if not (lower <= lower) { return 12; }
    if not (lower > t) { return 13; }
    if not (lower >= lower) { return 14; }
    if lower < t { return 15; }

    return 0;
}
