unit generic_variant;

use cstd.stdio;

variant Maybe<T> {
    Some T;
    None;
}

Maybe<int> bump(Maybe<int> value) {
    return match move value {
        Maybe<int>.Some(x): Maybe<int>.Some(x + 1);
        Maybe<int>.None: Maybe<int>.None;
    };
}

int main() {
    // SAFETY: the test driver only writes to stdout through C stdio.
    unsafe {
        Maybe<int> first = Maybe<int>.Some(4);
        Maybe<int> second = bump(move first);
        int got = match second {
            Maybe<int>.Some(x): x;
            Maybe<int>.None: 0;
        };
        if got != 5 {
            puts(c"bump");
            return 1;
        }

        Maybe<int> bare = Some(7);
        int bare_got = match bare {
            Maybe<int>.Some(x): x;
            Maybe<int>.None: 0;
        };
        if bare_got != 7 {
            puts(c"bare");
            return 2;
        }

        Maybe<int> none = Maybe<int>.None;
        match none {
            Maybe<int>.Some(x): {
                puts(c"none");
                return 3;
            }
            Maybe<int>.None: { }
        }

        Maybe<String> text = Maybe<String>.Some("mulan");
        match text {
            Maybe<String>.Some(s): {
                if s.length() != 5 {
                    puts(c"string payload");
                    return 4;
                }
            }
            Maybe<String>.None: {
                puts(c"string none");
                return 5;
            }
        }

        puts(c"generic variant ok");
    }
    return 0;
}