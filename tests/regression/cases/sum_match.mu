unit sum_match;

use cstd.stdio;

// `match` on a variant: bindings, exhaustiveness, `else` and reference payloads
// (the bound local owns a reference for the duration of the arm).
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
    Obj Box;
    Empty;
}

// A sum-typed parameter: dispatch is the only way to read the payload.
int describe(Value v) {
    return match v {
        Value.Int(n): n * 2;
        Value.Pair(a, b): a * 10 + b;
        Value.Text(s): 100;
        Value.None: -1;
    };
}

int main() {
    // SAFETY: the test driver only writes to stdout through C stdio.
    unsafe {
        if describe(Value.Int(21)) != 42 { printf(c"int\n"); return 1; }
        if describe(Value.Pair(4, 5)) != 45 { printf(c"pair\n"); return 2; }
        if describe(Value.Text(c"hi")) != 100 { printf(c"text\n"); return 3; }
        if describe(Value.None) != -1 { printf(c"none\n"); return 4; }

        // `else` covers the rest.
        Value v = Value.Pair(1, 2);
        int seen = 0;
        match v {
            Value.Int(n): { seen = 1; }
            else: { seen = 9; }
        }
        if seen != 9 { printf(c"else\n"); return 5; }

        // A reference payload: the binding keeps the object alive inside the arm and
        // releases it after.
        Holder h = Holder.Obj(new Box(7));
        int id = 0;
        match h {
            Holder.Obj(b): {
                id = b.id;
                if live != 1 { printf(c"binding live\n"); return 6; }
            }
            Holder.Empty: { id = -1; }
        }
        if id != 7 { printf(c"payload\n"); return 7; }
        if live != 1 { printf(c"after arm\n"); return 8; }

        // The sum itself releases its payload at scope exit.
        {
            Holder tmp = Holder.Obj(new Box(8));
            int t = 0;
            match tmp {
                Holder.Obj(b): { t = b.id; }
                Holder.Empty: { t = 0; }
            }
            if t != 8 { printf(c"temp\n"); return 9; }
        }
        if live != 1 { printf(c"temp released\n"); return 10; }

        puts(c"sum match ok");
    }
    return 0;
}
