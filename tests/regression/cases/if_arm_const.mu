unit if_arm_const;

use cstd.stdio;

// A selected `#if` arm's manifest constants are visible to later directives; a dead arm's
// constants do not leak (S18.4.R05).
const int ON = 1;

#if ON == 1 {
    const int B = 2;
}
#else {
    const int B = 3;
}

#if B == 2 {
    const int D = 1;
}
#else {
    const int D = 0;
}

#if D == 1 {
    #if B == 2 {
        const int E = 5;
    }
    #else {
        const int E = 6;
    }
}
#else {
    const int E = 7;
}

int main() {
    // SAFETY: the test uses stdout.
    unsafe { printf(c"%d %d %d\n", B, D, E); }
    return 0;
}
