unit catch_non_exception;

int main() {
    try {
        return 0;
    } catch (int e) {
        return 1;
    }
}
