use std.comptime;

int main() {
#if is_defined("FEATURE") {
    return 0;
}
#else {
    return 1;
}
}
