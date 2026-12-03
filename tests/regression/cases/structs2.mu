unit structs2;

use cstd.stdio;

struct Inner { int a, b; }
struct Outer { Inner inner; String name; int[3] nums; }

int sum(Inner x) { return x.a + x.b; }

int main() {
    // SAFETY: the test driver only writes to stdout through C stdio.
    unsafe {
        Outer o = {};
        o.inner.a = 1;
        o.inner.b = 2;
        o.name = "hi";
        o.nums[0] = 7;

        Outer p = o;
        p.inner.a = 9;
        if o.inner.a == 1 and p.inner.a == 9 { puts(c"nested copy ok"); }
        if sum(o.inner) == 3 { puts(c"nested pass ok"); }
        if o.name == "hi" and o.name.length() == 2 { puts(c"string field ok"); }
        if p.nums[0] == 7 { puts(c"array field copy ok"); }

        for i in 0..3 {
            o.nums[i] += 1;
        }
        if o.nums[0] == 8 and p.nums[0] == 7 { puts(c"array field ref ok"); }
    }
    return 0;
}
