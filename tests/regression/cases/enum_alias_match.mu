// enum_alias_match — same-valued enum members are distinct patterns; the first arm wins at runtime.
unit enum_alias_match;

use cstd.stdio;

enum Flag { A = 1, B = 1 }

int main() {
    // SAFETY: the test driver only writes to stdout through C stdio.
    unsafe {
        Flag f = Flag.A;
        int hit = 0;
        match f {
            Flag.A: { hit = 1; }
            Flag.B: { hit = 2; }
        }
        if hit != 1 {
            puts(c"alias");
            return 1;
        }
        puts(c"enum alias match ok");
    }
    return 0;
}
