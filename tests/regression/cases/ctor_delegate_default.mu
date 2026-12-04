unit ctor_delegate_default;

use cstd.stdio;

// A delegating constructor owns no field step: the target constructor applies the default
// member initializers (S07.2.R03.4).
class Cfg {
public:
    const int id = 3;
    const int k = 2;
    Cfg(int i) : id(i) { }
    Cfg() : Cfg(5) { }
    int get() const { return id * 10 + k; }
}

class Frozen {
public:
    const int a = 7;
    const int b;
    Frozen(int x) : b(x) { }
    Frozen() : Frozen(4) { }
    int sum() const { return a + b; }
}

int main() {
    // SAFETY: the test uses stdout.
    unsafe {
        Cfg c = new Cfg();
        if c.get() != 52 { puts(c"class default + delegate"); return 1; }
        Frozen f = new Frozen();
        if f.sum() != 11 { puts(c"class default + delegate"); return 2; }
        puts(c"ctor delegate default ok");
    }
    return 0;
}
