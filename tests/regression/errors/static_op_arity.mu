unit static_op_arity;

struct S {
    int v;
    static bool operator==(S a) { return a.v == 0; }
}

int main() {
    S a = {1};
    S b = {1};
    return a == b;
}
