unit generic_infer_conflict;

T pick<T>(T a, T b) { return a; }

int main() {
    pick(1, 2L);
    return 0;
}
