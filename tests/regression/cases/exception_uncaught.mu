unit exception_uncaught;

use cstd.stdio;

class MyError : Exception {
    public int code;
    MyError(int c) { code = c; }
}

int main() {
    // SAFETY: the test deliberately rethrows an uncaught error.
    unsafe {
        try {
            throw new MyError(9);
        } catch (MyError e) {
            throw e;               // not caught again: this one aborts
        }
        printf(c"unreachable\n");
    }
    return 0;
}
