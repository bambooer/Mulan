unit cast_struct_int; struct P { int x; } int main() { P p = {1}; int y = p as int; return 0; }
