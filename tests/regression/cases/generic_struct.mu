unit generic_struct;

use cstd.stdio;

struct Box<T> {
    T v;
}

struct Pair<A, B> {
    A first;
    B second;
}

int main() {
    // SAFETY: the test driver only writes to stdout through C stdio.
    unsafe {
        Box<int> b = {};
        b.v = 42;

        Pair<int, long> p = {};
        p.first = 7;
        p.second = 9;

        Box<Box<int>> nested = {};
        nested.v.v = 3;

        int sum = b.v + p.first + (p.second as int) + nested.v.v;
        if sum == 61 { puts(c"generic struct ok"); }
    }
    return 0;
}