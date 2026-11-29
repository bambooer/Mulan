int pick(bool c) {
    int a = 1 if c else 0;
    return a;
}

int main() {
    return pick(true) - 1 + pick(false) + (2 if 3 > 4 else 0);
}
