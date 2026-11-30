class C {
    C() { }
}

int main() {
    C c = null;
    match c {
        null if false: { return 1; }
        null: { }
        else: { return 2; }
    }

    C live = new C();
    match live {
        null: { return 3; }
        else if true: { }
    }
    return 0;
}