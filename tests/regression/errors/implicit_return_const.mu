unit implicit_return_const;

nocopy struct Resource {
    int value;
    Resource(int v) { value = v; }
    Resource(move Resource other) { value = other.value; other.value = -1; }
    void operator=(move Resource other) { value = other.value; other.value = -1; }
    ~Resource() { }
}

Resource make() {
    const Resource local = Resource(1);
    return local;
}

int main() { return 0; }
