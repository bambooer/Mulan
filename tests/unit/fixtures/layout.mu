packed struct P {
    byte a;
    int b;
}

align(16) struct A {
    int a;
}

packed align(8) struct B {
    byte a;
    int b;
}

packed union U {
    byte a;
    int b;
}

int main() {
    return (offsetof(P, b) as int) - 1
         + (sizeof(P) as int) - 5
         + (alignof(P) as int) - 1
         + (sizeof(A) as int) - 16
         + (alignof(A) as int) - 16
         + (offsetof(B, b) as int) - 1
         + (sizeof(B) as int) - 8
         + (sizeof(U) as int) - 4
         + (alignof(U) as int) - 1;
}
