unit match_or;

use cstd.stdio;

variant Value {
    Int int;
    Long int;
    Text String;
    None;
    Empty;
}

int payload(Value v) {
    return match v {
        Value.Int(n) | Value.Long(n): n;
        Value.Text(s): 1;
        Value.None: 0;
        Value.Empty: -1;
    };
}

int pick(Value v) {
    return match v {
        Value.Int(n) | Value.Long(n) if n > 10: 99;
        Value.Int(n) | Value.Long(n): n;
        else: 0;
    };
}

int unit_kind(Value v) {
    int k = 0;
    match v {
        Value.None | Value.Empty: { k = 7; }
        else: { k = 9; }
    }
    return k;
}

int main() {
    // SAFETY: the test driver only writes to stdout through C stdio.
    unsafe {
        if payload(Value.Int(5)) != 5 { puts(c"int"); return 1; }
        if payload(Value.Long(7)) != 7 { puts(c"long"); return 2; }
        if payload(Value.None) != 0 { puts(c"none"); return 3; }
        if payload(Value.Empty) != -1 { puts(c"empty"); return 4; }

        if pick(Value.Int(12)) != 99 { puts(c"guard hit"); return 5; }
        if pick(Value.Long(12)) != 99 { puts(c"guard hit long"); return 6; }
        if pick(Value.Int(3)) != 3 { puts(c"guard fallthrough"); return 7; }
        if pick(Value.Long(3)) != 3 { puts(c"guard fallthrough long"); return 8; }
        if pick(Value.None) != 0 { puts(c"guard else"); return 9; }

        if unit_kind(Value.None) != 7 or unit_kind(Value.Empty) != 7 or
            unit_kind(Value.Int(1)) != 9 {
            puts(c"comma list over alternatives");
            return 10;
        }

        puts(c"match or ok");
    }
    return 0;
}
