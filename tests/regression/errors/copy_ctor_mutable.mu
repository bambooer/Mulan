unit copy_ctor_mutable;
struct Buf { int* p; Buf(ref Buf o) { p = o.p; } }
int main(){ return 0; }
