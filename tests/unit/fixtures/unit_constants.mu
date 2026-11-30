const int N = 4;
const int M = N * 2;
const bool FLAG = true;
const String GREETING = "hi";

int main() {
    int[M] values = {};
    if values.length() != 8 { return 1; }
    if FLAG == false { return 2; }
    if GREETING.length() != 2 { return 3; }
    return N - 4;
}