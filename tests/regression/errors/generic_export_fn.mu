unit generic_export_fn;

// A generic declaration is monomorphized and has no C ABI symbol, so it cannot be exported.
export T id<T>(T x) { return x; }

int main() {
    return id(1);
}
