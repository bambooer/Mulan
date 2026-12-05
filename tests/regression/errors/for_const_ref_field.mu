unit for_const_ref_field;
struct S { int v; }
int main() { S[] arr = new S[2]; for const ref x in arr { x.v = 42; } return 0; }