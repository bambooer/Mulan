unit packed_explicit_align_field;
align(16) struct A { int x; }
packed struct P { A a; }
int main() { return 0; }
