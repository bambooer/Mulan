unit compound_assign;

use cstd.stdio;

struct V {
    int x;
    static V operator+(V a, V b) { return V(a.x + b.x); }
    static V operator-(V a, V b) { return V(a.x - b.x); }
    static V operator*(V a, int k) { return V(a.x * k); }
}

int main() {
    // SAFETY: the test driver only writes to stdout through C stdio.
    unsafe {
        V v = {10};
        V w = {3};
        v += w;
        if v.x != 13 { puts(c"add"); return 1; }
        v -= w;
        if v.x != 10 { puts(c"sub"); return 2; }
        v *= 2;
        if v.x != 20 { puts(c"mul"); return 3; }
        v = v + V(1);
        if v.x != 21 { puts(c"inc"); return 4; }
        v += V(4);
        if v.x != 25 { puts(c"add int"); return 5; }

        String s = "ab";
        s += "cd";
        if s.length() != 4 { puts(c"string"); return 7; }

        V[] arr = new V[2];
        arr[0] = V(1);
        arr[1] = V(2);
        arr[0] += arr[1];
        if arr[0].x != 3 { puts(c"subscript"); return 8; }

        puts(c"compound assign ok");
    }
    return 0;
}