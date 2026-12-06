unit implicit_return_nomove;

nocopy nomove struct Resource {
    int value;
    Resource(int v) { value = v; }
    ~Resource() { }
}

Resource make() {
    Resource local = Resource(1);
    return local;
}

int main() { return 0; }
