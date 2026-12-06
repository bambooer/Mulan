unit struct_dtor_returnstmt; nocopy nomove struct S { int v; S(){v=0;} ~S(){ return; } } int main(){ S a = {}; return 0; }
