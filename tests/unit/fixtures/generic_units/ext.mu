public unit;

use lib;

extend lib.Holder<T> {
    T twice() const {
        return this.value;
    }
}
