unit member_visibility;

use cstd.stdio;

// Member-level visibility prefixes (`public`/`private` before the declaration)
// work alongside `public:` / `private:` sections; fields default to public.
struct S {
    public int a;
    private int b;
    int c;

    S(int x, int y, int z) { a = x; b = y; c = z; }
    public int sum() { return a + b + c; }
    private int secret() { return b; }
    public int peek() { return secret(); }
}

struct Labeled {
    public:
    int visible;
    private:
    int hidden;

    public Labeled(int v, int h) { visible = v; hidden = h; }
    public int total() { return visible + hidden; }
}

int main() {
    // SAFETY: the test driver only writes to stdout through C stdio.
    unsafe {
        S s = S(1, 2, 3);
        if s.sum() != 6 { puts(c"prefix sum"); return 1; }
        if s.peek() != 2 { puts(c"private method"); return 2; }
        if s.a != 1 or s.c != 3 { puts(c"public fields"); return 3; }

        Labeled l = Labeled(4, 5);
        if l.total() != 9 { puts(c"section label"); return 4; }
        if l.visible != 4 { puts(c"section public field"); return 5; }

        puts(c"member visibility ok");
    }
    return 0;
}

