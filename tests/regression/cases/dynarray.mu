unit dynarray;

use cstd.stdio;

struct S { byte[] b; }
struct Box2 { int[] b; }

int addlen(byte[] b, int x) { return (b.length() as int) + x; }

S mk(int n) {
    S s = {new byte[n as isize]};
    return s;
}

Box2 keep(int[] b) {
    Box2 r = {};
    r.b = b;
    return r;
}

int main() {
    // SAFETY: the test driver only writes to stdout through C stdio.
    unsafe {
        byte[] b = new byte[4];
        b[0] = 7;
        b[1] = 9;
        if b.length() != 4 { puts(c"len failed"); return 1; }
        if b[0] != 7 or b[1] != 9 { puts(c"index failed"); return 2; }
        if (new byte[5]).length() != 5 { puts(c"temp len failed"); return 3; }
        if (new byte[2])[0] != 0 { puts(c"temp index failed"); return 4; }

        int[] z = {};
        if z.length() != 0 { puts(c"zero slice failed"); return 5; }
        int n = 0;
        for v in z { n += 1; }
        if n != 0 { puts(c"empty for failed"); return 6; }

        int[] q = {1, 2, 3};
        if q.length() != 3 or q[2] != 3 { puts(c"aggregate failed"); return 7; }

        int[] t = q;
        t[0] = 9;
        if q[0] != 9 { puts(c"handle share failed"); return 10; }
        int[] self = {4, 5};
        self = self;
        if self[1] != 5 { puts(c"self assign failed"); return 11; }
        if addlen(b, 1) != 5 { puts(c"param failed"); return 12; }


        {
            S st = mk(3);
            if st.b.length() != 3 { puts(c"struct field failed"); return 22; }
            S st2 = st;
            st2.b[0] = 4;
            if st.b[0] != 4 { puts(c"struct share failed"); return 23; }
        }

        {
            Box2 box = keep(q);
            if box.b.length() != 3 or box.b[1] != 2 { puts(c"borrow store failed"); return 24; }
            box.b[0] = 33;
            if q[0] != 33 { puts(c"stored share failed"); return 25; }
        }

        int sum = 0;
        for v in q { sum += v; }
        if sum != 38 { puts(c"for failed"); return 26; }
        for ref v in q { v += 1; }
        if q[0] != 34 { puts(c"for ref failed"); return 27; }

        puts(c"dynamic array ok");
    }
    return 0;
}