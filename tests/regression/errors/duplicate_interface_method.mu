unit duplicate_interface_method;

interface I {
    int f();
    int f();
}

int main() { return 0; }
