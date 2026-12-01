use std.option;
use std.result;

int main() {
    Option<int> some = Some(5);
    Option<int> none = None;
    if not is_some(some) { return 1; }
    if is_none(some) { return 2; }
    if not is_none(none) { return 3; }
    if unwrap_or(some, 0) != 5 { return 4; }
    if unwrap_or(none, 7) != 7 { return 5; }

    Result<int, int> ok = Ok(3);
    Result<int, int> err = Err(9);
    if not is_ok(ok) { return 6; }
    if is_ok(err) { return 7; }
    if not is_err(err) { return 8; }
    if unwrap_or(ok, 0) != 3 { return 9; }
    if unwrap_or(err, 1) != 1 { return 10; }

    // A managed payload keeps its reference count through the helpers.
    int flag = 0;
    Option<int*> pointer = Some(&flag);
    if unwrap_or(pointer, null) != &flag { return 11; }
    return 0;
}