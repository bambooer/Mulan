use math;

int main() {
    math.P p = math.make(5);
    if p.v != 5 { return 1; }
    if math.twice(p.v) != 10 { return 2; }
    return 0;
}
