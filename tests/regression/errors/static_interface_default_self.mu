unit static_interface_default_self;

interface I {
    static Self make() { return 0 as Self; }
}

int main() { return I.make(); }
