struct Q {
    int v;
}

extend Q {
    int tag() const { return 1; }
}

extend Q {
    int tag() const { return 2; }
}

int main() {
    return 0;
}
