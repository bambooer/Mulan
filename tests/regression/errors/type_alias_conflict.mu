unit type_alias_conflict;

// An alias and a type declaration cannot share a name in the same unit.
struct S {
    int x;
}

type S = int;

int main() {
    return 0;
}
