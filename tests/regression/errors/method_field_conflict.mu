unit method_field_conflict;

// A method and a field of the same type cannot share a name (S03.2).
class C {
    int x;
    int x() { return 1; }
}

int main() {
    return 0;
}
