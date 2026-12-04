unit operator_result_assign;

use cstd.stdio;

// An operator result assigned to a class destination is taken over instead of being
// copied and leaked.
unsafe int live;

class Box {
    public int id;
    Box(int x) {
        id = x;
        // SAFETY: test counter.
        unsafe { live += 1; }
    }
    ~Box() {
        // SAFETY: test counter.
        unsafe { live -= 1; }
    }

    static Box operator+(Box a, Box b) { return new Box(a.id + b.id); }
}

int main() {
    // SAFETY: test driver.
    unsafe {
        Box x = new Box(0);
        Box a = new Box(1);
        Box b = new Box(2);
        x = a + b;
        if x.id != 3 or live != 3 { puts(c"operator result"); return 1; }
        puts(c"operator result assign ok");
    }
    return 0;
}
