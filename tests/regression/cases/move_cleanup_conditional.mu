unit move_cleanup_conditional;

use cstd.stdio;

unsafe int alive;

nocopy struct R {
    int id;

    R(int n) {
        id = n;
        // SAFETY: the test driver owns this counter.
        unsafe { alive += 1; }
    }

    R(move R other) {
        id = other.id;
        // SAFETY: the test driver owns this counter.
        unsafe { alive += 1; }
    }

    void operator=(move R other) { id = other.id; }

    ~R() {
        // SAFETY: the test driver owns this counter.
        unsafe { alive -= 1; }
    }
}

int main() {
    // SAFETY: the test driver only writes to stdout through C stdio.
    unsafe {
        // 1. The move is never executed: the enclosing scope still destroys the value.
        {
            R x = R(1);
            if false {
                R y = move x;
            }
            if alive != 1 { puts(c"destroyed early"); return 1; }
        }
        if alive != 0 { puts(c"leaked"); return 2; }

        // 2. The move is executed: the inner scope owns the value from then on.
        {
            R x = R(2);
            if true {
                R y = move x;
                if alive != 2 { puts(c"move dropped the value"); return 3; }
                if y.id != 2 { puts(c"moved value"); return 4; }
            }
            if alive != 1 { puts(c"inner scope cleanup"); return 5; }
        }

        // 3. Each loop iteration starts unmoved again.
        {
            int n = 0;
            while n < 2 {
                R x = R(10 + n);
                if n == 0 {
                    R y = move x;
                }
                n += 1;
            }
            if alive != 0 { puts(c"loop cleanup"); return 6; }
        }

        // 4. `break` runs the cleanup of the scopes it leaves.
        {
            int k = 0;
            while k < 1 {
                R x = R(7);
                if false {
                    R y = move x;
                }
                k += 1;
                break;
            }
            if alive != 0 { puts(c"break cleanup"); return 7; }
        }

        puts(c"move_cleanup_conditional ok");
    }
    return 0;
}