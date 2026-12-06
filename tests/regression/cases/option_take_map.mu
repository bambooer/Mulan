unit option_take_map;

use std.option;

nocopy struct Payload { int value; }

int main() {
    Option<Payload> some = Some(Payload(5));
    Option<int> mapped = take_map(move some, (Payload p) => p.value);
    int value = take(move mapped);
    if value != 5 { return 1; }

    Option<Payload> none = None;
    Option<int> empty = take_map(move none, (Payload p) => p.value);
    if empty.is_some() { return 2; }
    return 0;
}
