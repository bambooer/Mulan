unit cast_class_interface;

use cstd.stdio;

interface IAnimal {
    int legs();
}

class Cat : IAnimal {
    int n;
    Cat() { n = 4; }
    int legs() { return n; }
}

int main() {
    // SAFETY: the test driver only writes to stdout through C stdio.
    unsafe {
        Cat c = new Cat();
        IAnimal a = c as IAnimal;
        if a.legs() != 4 { puts(c"cast"); return 1; }
        puts(c"cast class interface ok");
    }
    return 0;
}