unit generic_too_many_args;

T id<T>(T x) { return x; }

int main() {
    return id<int, int>(1);
}
