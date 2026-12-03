unit derive_compare;

use cstd.stdio;

struct N {
    int v;

    static bool operator==(N a, N b) { return a.v == b.v; }
    static bool operator<(N a, N b) { return (a.v < b.v); }
}

struct NeverLess {
    int v;

    static bool operator==(NeverLess a, NeverLess b) { return true; }
    static bool operator<(NeverLess a, NeverLess b) { return false; }
}

struct Reverse {
    int v;

    static bool operator==(Reverse a, Reverse b) { return a.v == b.v; }
    static bool lt(Reverse a, Reverse b) { return a.v < b.v; }
    static bool gt(Reverse a, Reverse b) { return a.v > b.v; }
    static bool operator<(Reverse a, Reverse b) { return Reverse.lt(a, b); }
    static bool operator>(Reverse a, Reverse b) { return Reverse.gt(a, b); }
}

int main() {
    // SAFETY: the test driver only writes to stdout through C stdio.
    unsafe {
        N one = {1};
        N two = {2};
        if not (one < two) { puts(c"<"); return 1; }
        if one > two { puts(c">"); return 2; }
        if not (one <= two) { puts(c"<="); return 3; }
        if one >= two { puts(c">="); return 4; }
        if not (one != two) { puts(c"!="); return 5; }

        N one2 = {1};
        if one < one2 or one2 < one { puts(c"< equal"); return 6; }
        if one > one2 or one2 > one { puts(c"> equal"); return 7; }
        if not (one <= one2) or not (one >= one2) { puts(c"inclusive equal"); return 8; }
        if one != one2 { puts(c"!= equal"); return 9; }

        NeverLess a = {1};
        NeverLess b = {9};
        if a < b or b < a { puts(c"nl <"); return 10; }
        if a > b or b > a { puts(c"nl >"); return 11; }
        if not (a <= b) or not (b <= a) { puts(c"nl <="); return 12; }
        if not (a >= b) or not (b >= a) { puts(c"nl >="); return 13; }

        Reverse r1 = {1};
        Reverse r2 = {2};
        if r1 > r2 or not (r2 > r1) { puts(c"declared > not used"); return 14; }

        puts(c"derive compare ok");
    }
    return 0;
}