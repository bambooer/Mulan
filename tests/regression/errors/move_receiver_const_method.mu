unit move_receiver_const_method;

struct S { int take() const move { return 1; } }

int main() { S s = {}; return s.take() - 1; }
