unit if_dead_use;

use std.comptime;

// The arm is false on every platform, so its `use` never joins the dependency graph.
#if target_os == TargetOS.Windows and target_os == TargetOS.Linux {
    use nosuch.thing;
}

int main() {
    return 0;
}