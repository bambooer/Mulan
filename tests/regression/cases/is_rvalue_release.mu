unit is_rvalue_release;

use cstd.stdio;

unsafe int live;

interface Animal { }

class Dog : Animal {
    public int tag;
    Dog(int t) {
        tag = t;
        // SAFETY: test counter.
        unsafe { live += 1; }
    }
    ~Dog() {
        // SAFETY: test counter.
        unsafe { live -= 1; }
    }
}

Animal fetch() { return new Dog(1); }

int main() {
    // SAFETY: test driver.
    unsafe {
        {
            if fetch() is Dog d {
                if d.tag != 1 { puts(c"tag"); return 1; }
            }
        }
        if live != 0 { printf(c"is leak live=%d\n", live); return 2; }
        puts(c"is rvalue release ok");
    }
    return 0;
}
