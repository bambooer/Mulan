export int counter = 7;
export double ratio = 1.5;
export bool flag = true;

int main() {
    // SAFETY: single-threaded access to exported globals
    unsafe {
        int checked = 1 if flag else 0;
        int ratio_ok = 1 if ratio > 1.4 else 0;
        return counter - 7 + checked + ratio_ok - 2;
    }
}
