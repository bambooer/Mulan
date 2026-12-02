use opt_b;

int main() {
    Option<int> o = Some(1);
    return o.tag() - 2;
}
