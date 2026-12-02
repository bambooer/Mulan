int bad<N: isize>(int x) {
    return N;
}

int main() {
    return bad<3>(1);
}
