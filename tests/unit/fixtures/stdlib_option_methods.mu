use std.option;
use std.result;

int main() {
    Option<int> some = Some(5);
    Option<int> none = None;
    if not some.is_some() { return 1; }
    if none.is_some() { return 2; }
    if not none.is_none() { return 3; }
    if some.unwrap_or(0) != 5 { return 4; }
    if none.unwrap_or(7) != 7 { return 5; }
    if some.unwrap() != 5 { return 6; }

    Result<int, int> ok = Ok(3);
    Result<int, int> err = Err(4);
    if not ok.is_ok() { return 7; }
    if ok.is_err() { return 8; }
    if not err.is_err() { return 9; }
    if ok.unwrap() != 3 { return 10; }
    if err.unwrap_or(1) != 1 { return 11; }

    int caught = 0;
    try {
        int value = none.unwrap();
        caught = value;
    } catch (InvalidOperationError e) {
        caught = 7;
    }
    if caught != 7 { return 12; }

    if not is_some(some) { return 13; }
    if unwrap_or(none, 9) != 9 { return 14; }
    return 0;
}
