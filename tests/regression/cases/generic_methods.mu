unit generic_methods;

use cstd.stdio;

struct Vec<T> {
    T[] data;

    isize length() { return data.length(); }

    T at(isize i) { return data[i]; }

    void fill(T v) {
        for ref x in data { x = v; }
    }
}

struct Wrap<T> {
    T v;

    T twice() { return v + v; }
}

int main() {
    // SAFETY: the test driver only writes to stdout through C stdio.
    unsafe {
        Vec<int> v = {new int[3]};
        v.fill(7);
        int s = v.at(0) + v.at(1) + v.at(2);
        isize n = v.length();

        Wrap<int> w = {21};
        int d = w.twice();

        if s == 21 and n == 3 and d == 42 { puts(c"generic methods ok"); }
    }
    return 0;
}