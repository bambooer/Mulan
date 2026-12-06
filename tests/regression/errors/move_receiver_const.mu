unit move_receiver_const;

use std.option;

nocopy struct Owned { int v; }

int main() {
    const Option<Owned> o = Some(Owned(1));
    Owned x = o.unwrap();
    return x.v - 1;
}
