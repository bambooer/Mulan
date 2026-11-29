export int base = 3;
export int computed = 2 * (3 + 4) - 1;
export bool flag = 2 < 3;
export double ratio = 1.0 / 4.0;

int main() {
    // SAFETY: single-threaded access to exported globals
    unsafe {
        int ok = 1 if flag else 0;
        int ratio_ok = 1 if ratio > 0.2 else 0;
        return computed - 13 + ok + ratio_ok - 2;
    }
}
