// generic_arity_disambig — an explicit type-argument list disambiguates same-name templates by arity
// before the ambiguity check.
unit generic_arity_disambig;

use std.result;
use cstd.stdio;

int main() {
    // SAFETY: the test driver only writes to stdout through C stdio.
    unsafe {
        Result<int, int> e = Err(7);
        if unwrap_or<int, int>(e, 0) != 0 { puts(c"unwrap"); return 1; }
        puts(c"generic arity disambig ok");
    }
    return 0;
}
