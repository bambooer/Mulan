unit inc;

use cstd.stdio;

int main() {
    // SAFETY: the test driver only writes to stdout through C stdio.
    unsafe {
        int i = 0;
        i++;
        i++;
        ++i;
        if i != 3 { puts(c"inc fail"); return 1; }

        int j = 0;
        j++;
        j++;
        if j != 2 { puts(c"inc same line fail"); return 2; }

        int k = 5;
        --k;
        if k != 4 { puts(c"dec fail"); return 3; }

        int* p = &i;
        (*p)++;
        if i != 4 { puts(c"ptr inc fail"); return 4; }
        *p++;
        if i != 5 { puts(c"deref suffix inc fail"); return 5; }

        puts(c"inc ok");
    }
    return 0;
}