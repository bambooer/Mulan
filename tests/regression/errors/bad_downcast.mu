unit bad_downcast;

class A { A() { } }
class B { B() { } }

int main() {
    A a = new A();
    B b = a as B;
    return 0;
}
