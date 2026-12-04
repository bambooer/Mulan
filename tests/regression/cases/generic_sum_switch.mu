unit generic_sum_switch;

use cstd.stdio;

// A `match` on a variant inside a generic body keeps its arms after substitution.
T get_or<T>(Option<T> o, T dflt) {
    return match o {
        Some(v): v;
        None: dflt;
    };
}

int main() {
    // SAFETY: the test driver only writes to stdout through C stdio.
    unsafe {
        Option<int> some = Some(42);
        Option<int> none = None;
        Option<double> half = Some(2.5);
        int a = get_or<int>(some, -1);
        int b = get_or<int>(none, -1);
        double c = get_or<double>(half, -1.0);
        printf(c"%d %d %.2f\n", a, b, c);
    }
    return 0;
}
