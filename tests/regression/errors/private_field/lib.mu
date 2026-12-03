public unit lib;

struct S {
    int visible;
    private:
    int hidden;
    public:
    S() {
        visible = 0;
        hidden = 0;
    }
}

public S make() {
    return S();
}
