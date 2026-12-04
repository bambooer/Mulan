unit private_field_init;

struct S {
    private:
    int hidden;
}

int main() {
    S s = {1};
    return 0;
}
