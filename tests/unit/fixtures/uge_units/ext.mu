public unit;

use lib;

extend Holder<T> {
    int answer() const {
        return 42;
    }

    T id<T>(T x) const {
        return x;
    }
}
