struct S {
    int v;
}

void copy_only<T: copyable(T)>(T value) { }
void move_only<T: movable(T)>(T value) { }
void pod_only<T: is_pod(T)>(T value) { }
void nothrow_move<T: nothrow_moveable(T)>(T value) { }
void nothrow_default<T: nothrow_default(T)>(T value) { }
void nothrow_assign<T: nothrow_assignable(T)>(T value) { }

int main() {
    S s = S(1);
    copy_only(s);
    move_only(s);
    pod_only(s);
    nothrow_move(s);
    nothrow_default(s);
    nothrow_assign(s);
    return 0;
}