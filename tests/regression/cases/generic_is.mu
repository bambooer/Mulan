unit generic_is;

use cstd.stdio;

T get_or<T>(Option<T> o, T dflt) {
    match o {
        Some(v): { return v; }
        None: { }
    }
    return dflt;
}

bool has_value<T>(Option<T> o) {
    match o {
        Some(_): { return true; }
        None: { }
    }
    return false;
}

int main() {
    // SAFETY: the test driver only writes to stdout through C stdio.
    unsafe {
        Option<int> some = Some(5);
        Option<int> none = None;
        Option<double> half = Some(1.5);
        printf(c"%d %d %.1f %d %d\n", get_or<int>(some, -1), get_or<int>(none, -1),
               get_or<double>(half, -1.0), has_value<long>(Some(1)), has_value<long>(None));
    }
    return 0;
}