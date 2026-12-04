unit class_local_no_init;

// A class handle is a reference, not object storage: it must be initialized (S07.3.R01).
class Dog {
    int age;
}

int main() {
    Dog d;
    return 0;
}
