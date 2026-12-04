unit sum_basic;

use cstd.stdio;

variant Value {
    Int int;
    Pair int, int;
    Text const char*;
    None;
}

unsafe int live;

class Box {
    public int id;
    Box(int x) {
        id = x;
        // SAFETY: the test driver owns this counter.
        unsafe { live += 1; }
    }
    ~Box() {
        // SAFETY: the test driver owns this counter.
        unsafe { live -= 1; }
    }
}

variant Holder {
    Num int;
    Obj Box;
}

int main() {
    // SAFETY: the test driver only writes to stdout through C stdio.
    unsafe {
        if sizeof(Value) as int != 16 { puts(c"sizeof"); return 1; }
        if sizeof(Holder) as int != 16 { puts(c"sizeof holder"); return 2; }

        Value a = Value.Int(3);
        Value b = Value.Pair(4, 5);
        Value c = Value.Text(c"hi");
        Value d = Value.None;
        Value e = a;
        if sizeof(e) as int != 16 { puts(c"copy"); return 3; }

        {
            Box box = new Box(7);
            Holder h = Holder.Obj(box);
            box = null;
            if live != 1 { puts(c"retain"); return 4; }
            Holder h2 = h;
            if live != 1 { puts(c"copy retain"); return 5; }
            h2 = Holder.Num(0);
            if live != 1 { puts(c"overwrite release"); return 6; }
        }
        if live != 0 { puts(c"scope release"); return 7; }

        puts(c"sum basic ok");
    }
    return 0;
}
