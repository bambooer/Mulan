int main() {
#if false
    #error "dead branch must not fire"
#endif
#if true
    return 0;
#else
    return 1;
#endif
}
