unit implicit_return_move;

// `return local;` and `return param;` move a move-only value without an explicit `move`.

nocopy struct Resource {
    int value;
    Resource(int v) { value = v; }
    Resource(move Resource other) { value = other.value; other.value = -1; }
    void operator=(move Resource other) { value = other.value; other.value = -1; }
    ~Resource() { }
}

Resource make_local(int v) {
    Resource local = Resource(v);
    return local;
}

Resource pass_param(Resource value) {
    return value;
}

Resource explicit_move(int v) {
    Resource local = Resource(v);
    return move local;
}

int main() {
    Resource a = make_local(7);
    Resource b = pass_param(Resource(8));
    Resource c = explicit_move(9);
    return (a.value - 7) + (b.value - 8) + (c.value - 9);
}
