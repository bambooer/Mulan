int main() {
    String s = "abc";
    int ok = 0;
    try {
        byte b = s.at(1);
        ok = (b as int) - 98;
    } catch (IndexError e) {
        return 1;
    }
    try {
        byte c = s.at(5);
        ok = 99;
    } catch (IndexError e) {
        ok = ok + 2;
    }
    return ok - 2;
}
