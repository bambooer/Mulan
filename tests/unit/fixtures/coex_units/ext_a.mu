public unit;

use lib;

extend lib.P {
    int tag() const {
        return 1;
    }

    T ident<T>(T x) const {
        return x;
    }
}
