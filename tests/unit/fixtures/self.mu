interface Chain {
    Self identity();
}

class Node : Chain {
    int v;
    Node(int x) { v = x; }
    Node identity() { return this; }
}

interface Clone {
    Self clone() const;
    Self twice() const { return this.clone(); }
}

class C : Clone {
    int v;
    C(int x) { v = x; }
    C clone() const { return new C(v); }
}

int main() {
    Node n = new Node(3);
    Node m = n.identity();
    C c = new C(2);
    C d = c.twice();
    return m.v - 3 + d.v - 2;
}
