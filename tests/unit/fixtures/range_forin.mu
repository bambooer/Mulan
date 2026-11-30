int main() {
    int sum = 0;
    for x in 1..4 { sum = sum + x; }
    if sum != 6 { return 1; }

    int closed = 0;
    for x in 1..=3 { closed = closed + x; }
    if closed != 6 { return 2; }

    int indexed = 0;
    for i, x in 1..4 { indexed = indexed + (i as int); }
    if indexed != 3 { return 4; }

    int moved = 0;
    for move x in 1..4 { moved = moved + x; }
    if moved != 6 { return 5; }

    int stepped = 0;
    for x in 0..6 step 2 { stepped = stepped + x; }
    if stepped != 6 { return 3; }
    return 0;
}