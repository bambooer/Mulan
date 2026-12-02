public unit;

use lib;

extend lib.P {
    int doubled() const {
        return this.v * 2;
    }

    T ident<T>(T x) const {
        return x;
    }
}
