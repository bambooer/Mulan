union U {
    int i;
    float f;
}

int main() {
    U u = {7};
    int a = u.i;
    u.f = 1.5;
    float g = u.f;
    return a - 7 + (sizeof(U) as int) - 4 + (offsetof(U, f) as int);
}
