// range_ext.mu — range extensions: `..=` is inclusive, `step` stride, negative step counts down; range fill in braces
unit range_ext;

use cstd.stdio;

struct Box {
    int[3] v;
}

int main() {
    // SAFETY: the test driver only writes to stdout through C stdio.
    unsafe {
    int sum = 0;
    for i in 1..=5 {
        sum += i;
    }
    if sum == 15 {
        puts(c"inclusive ok");
    }

    sum = 0;
    for i in 0..10 step 2 {
        sum += i;
    }
    if sum == 20 {
        puts(c"step ok");
    }

    sum = 0;
    for i in 5..5 {
        sum += 100;
    }
    for i in 5..1 {
        sum += 100;
    }
    for i in 1..=0 {
        sum += 100;
    }
    if sum == 0 {
        puts(c"empty ok");
    }

    sum = 0;
    for i, x in 10..=12 {
        sum += ((i as int) * x);
    }
    if sum == 35 {
        puts(c"index ok");
    }

        return 0;
    }
}
