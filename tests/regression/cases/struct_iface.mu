// struct_iface.mu — static satisfaction of `struct S : I`: list interfaces only, explicit members
unit struct_iface;

use cstd.stdio;

interface Animal {
    void speak();
}

interface Named {
    usize name_len();
}

struct Cat : Animal {
    int lives;

    void speak() {
        // SAFETY: writes a literal line to stdout.
        unsafe { puts(c"meow"); }
    }
}

struct Tagged : Animal, Named {
    int id;

    void speak() {
        // SAFETY: writes a literal line to stdout.
        unsafe { puts(c"tag"); }
    }

    usize name_len() { return 3; }
}

int main() {
    // SAFETY: the test driver only writes to stdout through C stdio.
    unsafe {
        Cat c = {9};
        c.speak();
        Tagged t = {1};
        t.speak();
        if c.lives == 9 and t.name_len() == 3 { puts(c"struct iface ok"); }
    }
    return 0;
}
