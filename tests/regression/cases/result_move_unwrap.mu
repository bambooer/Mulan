unit result_move_unwrap;

use std.result;

nocopy struct Payload { int value; }

int main() {
    Result<Payload, int> ok = Ok(Payload(3));
    if not ok.is_ok() { return 1; }
    Payload taken = (move ok).unwrap();
    if taken.value != 3 { return 2; }

    Result<Payload, int> err = Err(1);
    Payload fallback = (move err).unwrap_or(Payload(4));
    if fallback.value != 4 { return 3; }
    return 0;
}
