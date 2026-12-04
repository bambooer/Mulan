unit ctor_delegate_and_field;

// A delegating constructor hands the whole construction to the target; it cannot also
// initialize fields (S07.2.R03.4).
class Cfg {
    public int id;
    Cfg(int i) : id(i) { }
    Cfg() : Cfg(1), id(2) { }
}

int main() {
    return 0;
}
