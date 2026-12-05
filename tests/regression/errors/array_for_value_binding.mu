unit array_for_value_binding;

int main() {
    int[2][4] a = {};
    int sum = 0;
    for row in a {
        sum += row[0];
    }
    return sum;
}
