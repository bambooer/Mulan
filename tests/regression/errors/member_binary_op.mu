unit member_binary_op;

struct S {
    int v;
    bool operator==(S o) { return v == o.v; }
}

int main() {
    S a = {1};
    S b = {1};
    return a == b;
}
