unit ctor_unknown_initializer;

// A constructor initializer names a field of the type (S07.2.R03.4).
class Cfg {
    public int id;
    Cfg() : nope(1) { }
}

int main() {
    return 0;
}
