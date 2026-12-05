unit enum_cmp_cross;

enum A { X }
enum B { Y }

int main() {
    if A.X == B.Y { return 1; }
    return 0;
}
