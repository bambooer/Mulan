int main() {
    String s = "aé中";
    int r = 0;
    r = r + s.char_at(0) - 97;
    r = r + s.char_at(1) - 233;
    r = r + s.char_at(2) - 20013;
    try {
        int missing = s.char_at(3);
        r = 100;
    } catch (IndexError e) {
        r = r + 1;
    }
    byte[] invalid_lead = {0xC0};
    String bad_lead = String.from_bytes(invalid_lead);
    bool rejected = false;
    try { int cp = bad_lead.char_at(0); r = 100; }
    catch (IndexError e) { rejected = true; }
    if not rejected { return 2; }

    byte[] bad_continuation = {0xE2, 0x28, 0xA1};
    String bad_tail = String.from_bytes(bad_continuation);
    rejected = false;
    try { int cp = bad_tail.char_at(0); r = 100; }
    catch (IndexError e) { rejected = true; }
    if not rejected { return 3; }

    byte[] overlong = {0xE0, 0x80, 0x80};
    String bad_overlong = String.from_bytes(overlong);
    rejected = false;
    try { int cp = bad_overlong.char_at(0); r = 100; }
    catch (IndexError e) { rejected = true; }
    if not rejected { return 4; }

    byte[] surrogate = {0xED, 0xA0, 0x80};
    String bad_surrogate = String.from_bytes(surrogate);
    rejected = false;
    try { int cp = bad_surrogate.char_at(0); r = 100; }
    catch (IndexError e) { rejected = true; }
    if not rejected { return 5; }

    byte[] too_large = {0xF4, 0x90, 0x80, 0x80};
    String bad_range = String.from_bytes(too_large);
    rejected = false;
    try { int cp = bad_range.char_at(0); r = 100; }
    catch (IndexError e) { rejected = true; }
    if not rejected { return 6; }

    return r - 1;
}
