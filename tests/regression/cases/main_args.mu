// main_args.mu — main with args: argc / argv (C ABI, argv is null-terminated)
unit main_args;

use cstd.stdio;

int main(int argc, char** argv) {
    // SAFETY: argv is the C runtime's null-terminated argument vector.
    unsafe {
        if argv == null {
            printf(c"argv is null\n");
            return 1;
        }
        // argv is null-terminated: element count must match argc
        int n = 0;
        while argv[n] != null {
            n += 1;
        }
        if n != argc {
            printf(c"argv count %d != argc %d\n", n, argc);
            return 2;
        }
        if argc < 1 {
            printf(c"argc < 1\n");
            return 3;
        }
        printf(c"main args ok\n");
    }
    return 0;
}
