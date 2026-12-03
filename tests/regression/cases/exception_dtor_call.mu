unit exception_dtor_call;

use cstd.stdio;

unsafe int live;

class Err : Exception {
    Err() { }
}

class Guard {
    Guard() {
        // SAFETY: the test driver owns this counter.
        unsafe { live += 1; }
    }
    ~Guard() {
        // SAFETY: the test driver owns this counter.
        unsafe { live -= 1; }
    }
}

int boom() {
    Guard g = new Guard();
    // SAFETY: the test deliberately throws through a destructor-carrying frame.
    unsafe { throw new Err(); }
    return 0;
}

int main() {
    // SAFETY: the test driver only writes to stdout through C stdio.
    unsafe {
        try {
            boom();
        } catch (Err e) {
            printf(c"%d\n", live);
        }
    }
    return 0;
}