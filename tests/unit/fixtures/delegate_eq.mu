int triple(int x) {
    return x * 3;
}

int main() {
    delegate (int) => int d = triple;
    delegate (int) => int n = null;
    int ok = 1 if d != null else 0;
    int empty = 1 if n == null else 0;
    return ok + empty - 2;
}
