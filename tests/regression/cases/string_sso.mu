unit string_sso;

use cstd.stdio;

int main() {
    String small = "abc";
    String large = "0123456789012345678901234";
    String joined = small + large;
    String empty = {};

    // A String is a 32-byte value; copy/move/drop use the SSO/large/static form.
    // SAFETY: the test driver only writes to stdout through C stdio.
    unsafe {
        printf(c"%d %d\n", sizeof(String) as int, sizeof(joined) as int);
        printf(c"%d %d %d %d\n", small.length() as int, large.length() as int,
               joined.length() as int, empty.length() as int);
        printf(c"%d %d\n", small.at(0) as int, large.char_at(0));
        printf(c"%s\n", joined.cstr());

        String[] parts = new String[2];
        parts[0] = "left";
        parts[1] = "right";
        printf(c"%d %s %s\n", parts.length() as int, parts[0].cstr(), parts[1].cstr());
    }

    // A String is sendable: this capture must compile (the runtime is sequential today).
    para { { isize ignored = small.length(); } }
    return 0;
}
