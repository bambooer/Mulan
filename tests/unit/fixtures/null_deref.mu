int main() {
    int* p = null;
    // SAFETY: exercising the runtime null guard on purpose
    unsafe {
        return *p;
    }
}
