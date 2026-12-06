unit member_unsafe_no_doc;

struct Counter {
    int value;
    unsafe int raw() const { return value; }
}

int main() { return 0; }
