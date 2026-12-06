unit delegate_code_field;

// 0.1 keeps the delegate representation opaque: no `.code` / `.env` language fields.

type Op = delegate (int) => int;

int triple(int x) { return x * 3; }

int main() {
    Op f = triple;
    void* code = f.code;
    return 0;
}
