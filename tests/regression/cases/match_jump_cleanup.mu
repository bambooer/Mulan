unit match_jump_cleanup;

use cstd.stdio;

unsafe int live;

class Box {
    int id;
    Box(int i) {
        id = i;
        // SAFETY: the test driver owns this counter.
        unsafe { live += 1; }
    }
    ~Box() {
        // SAFETY: the test driver owns this counter.
        unsafe { live -= 1; }
    }
}

Option<Box> make(int i) { return Some(new Box(i)); }

Box find_first() {
    for i in 0..20 {
        match make(i) {
            Some(b): { if b.id == 3 { return b; } }
            None: { }
        }
    }
    return null;
}

int main() {
    // SAFETY: the test driver only writes to stdout through C stdio.
    unsafe {
        for i in 0..20 {
            match make(i) {
                Some(b): { if b.id % 3 == 0 { continue; } }
                None: { }
            }
        }
        if live != 0 { puts(c"continue leak"); return 1; }

        for i in 0..6 {
            match make(i) {
                Some(b): { if b.id == 5 { break; } }
                None: { }
            }
        }
        if live != 0 { puts(c"break leak"); return 1; }

        Box b = find_first();
        if b.id != 3 or live != 1 { puts(c"return leak"); return 2; }
        b = null;
        if live != 0 { puts(c"return release"); return 3; }
        puts(c"match jump cleanup ok");
    }
    return 0;
}
