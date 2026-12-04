unit assign_this;

// `this` is the implicit receiver and cannot be rebound (S06.2.R01.1).
class C {
    int x;
    C() {
        this = this;
    }
}

int main() {
    return 0;
}
