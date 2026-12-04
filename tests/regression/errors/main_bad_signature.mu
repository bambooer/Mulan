unit main_bad_signature;

// `main` is `int main()` or `int main(int argc, char** argv)` (S06.6.R01).
int main(int argc) {
    return argc;
}
