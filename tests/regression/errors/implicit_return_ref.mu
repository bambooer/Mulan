unit implicit_return_ref;

nocopy struct Resource {
    int value;
    Resource(int v) { value = v; }
    Resource(move Resource other) { value = other.value; other.value = -1; }
    void operator=(move Resource other) { value = other.value; other.value = -1; }
    ~Resource() { }
}

Resource make(ref Resource source) {
    return source;
}

int main() { return 0; }
