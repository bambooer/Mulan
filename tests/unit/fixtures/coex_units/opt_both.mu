use opt_a;
use opt_b;

int main() {
    Option<int> o = Some(1);
    return o.tag();
}
