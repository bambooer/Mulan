unit result_take_map;

use std.result;

nocopy struct Payload { int value; }

int main() {
    Result<Payload, int> ok = Ok(Payload(6));
    Result<int, int> mapped = take_map(move ok, (Payload p) => p.value);
    int value = take(move mapped);
    if value != 6 { return 1; }

    Result<Payload, int> err = Err(7);
    Result<int, int> kept = take_map(move err, (Payload p) => p.value);
    if kept.is_ok() { return 2; }
    return 0;
}
