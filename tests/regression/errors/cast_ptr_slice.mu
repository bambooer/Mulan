unit cast_ptr_slice;
use std.mem;
int main() { int* p = mu_alloc(8) as int*; int[] s = p as int[]; mu_free(p as void*); return 0; }
