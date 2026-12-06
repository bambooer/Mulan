unit option_take;

use std.option;

nocopy struct Payload { int value; }

int main() {
    Option<Payload> some = Some(Payload(3));
    if not some.is_some() { return 1; }
    Payload taken = take(move some);
    if taken.value != 3 { return 2; }

    Option<Payload> none = None;
    if none.is_some() { return 3; }
    Payload fallback = take_or(move none, Payload(4));
    if fallback.value != 4 { return 4; }
    return 0;
}
