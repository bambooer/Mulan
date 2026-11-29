isize bytes() {
    return sizeof(int) + sizeof(long);
}

int main() {
    return (bytes() as int) - 12;
}
