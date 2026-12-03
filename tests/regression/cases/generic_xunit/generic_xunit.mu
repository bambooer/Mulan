unit generic_xunit;

use genx.lib;
use cstd.stdio;

// Same name as the library's `Item`, but a different type.
struct Item {
    int w;
}

int client_boxed(Box<Item> b) {
    return b.item.w;
}

int main() {
    // SAFETY: the test driver only writes to stdout through C stdio.
    unsafe {
        Box<Item> x = { { 7 } };
        if client_boxed(x) != 7 {
            puts(c"client instance fail");
            return 1;
        }

        Box<genx.lib.Item> y = genx.lib.lib_make(5);
        if genx.lib.lib_boxed(y) != 5 {
            puts(c"library instance fail");
            return 2;
        }

        puts(c"generic xunit ok");
    }
    return 0;
}