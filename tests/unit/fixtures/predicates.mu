struct S {
    int v;
}

void copy_only<T: copyable(T)>(T value) { }
void move_only<T: movable(T)>(T value) { }

int main() {
    S s = S(1);
    copy_only(s);
    move_only(s);
    return 0;
}