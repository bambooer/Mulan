unit weak_struct_field;

class C { int v; }
struct S { weak C x; }

int main() { return 0; }
