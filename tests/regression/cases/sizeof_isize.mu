unit sizeof_isize;

// `sizeof` / `alignof` / `offsetof` are `isize`, like `length()` and subscripts.
use cstd.stdio;

int main() {
    isize n = sizeof(int);
    isize m = sizeof(void*);
    if n != 4 {
        return 1;
    }
    if m != 8 {
        return 2;
    }
    isize total = sizeof(int) + sizeof(long);
    if total != 12 {
        return 3;
    }
    if sizeof(int) != 4 {
        return 4;
    }
    usize as_size_t = sizeof(int) as usize;
    if as_size_t != 4 {
        return 5;
    }
    // SAFETY: printf reads only a literal format.
    unsafe {
        printf(c"sizeof isize ok\n");
    }
    return 0;
}
