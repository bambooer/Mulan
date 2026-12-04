unit auto_null;

// `auto` needs one concrete type; `null` is a literal, not a type (S02.3.R08).
int main() {
    auto x = null;
    return 0;
}
