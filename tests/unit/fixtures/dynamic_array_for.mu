int main() {
    int[] a = new int[3];
    a[0] = 1;
    a[1] = 2;
    a[2] = 3;
    int sum = 0;
    for x in a {
        sum = sum + x;
    }
    return sum - 6;
}
