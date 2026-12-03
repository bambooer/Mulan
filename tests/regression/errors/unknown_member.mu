unit unknown_member;

struct S { int a; }

int main() {
    S s = {1};
    return s.nope;
}
