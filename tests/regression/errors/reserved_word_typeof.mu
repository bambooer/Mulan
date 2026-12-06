// SPEC 01 S01.3.R03: `typeof` is reserved for a future extension, so it cannot be used as a type
// name.
unit reserved_word_typeof;

struct typeof {
    int v;
}

int main() {
    return 0;
}
