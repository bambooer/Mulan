unit generic_dtor;

use cstd.stdio;

unsafe int live;

nocopy nomove struct Guard<T> {
    T v;

    Guard(T x) {
        v = x;
        // SAFETY: the test driver owns this counter.
        unsafe { live += 1; }
    }

    ~Guard() {
        // SAFETY: the test driver owns this counter.
        unsafe { live -= 1; }
    }
}

int main() {
    // SAFETY: the test driver only writes to stdout through C stdio.
    unsafe {
        {
            Guard<int> g = Guard<int>(5);
            if g.v != 5 {
                puts(c"ctor");
                return 1;
            }
            if live != 1 {
                puts(c"live");
                return 2;
            }
        }
        if live != 0 {
            puts(c"dtor");
            return 3;
        }
        puts(c"generic dtor ok");
    }
    return 0;
}