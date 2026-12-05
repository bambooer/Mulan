unit ref_return_param_copy;

struct Small {
    int[4] v;
}

// by-value receiver: the returned borrow points to the parameter copy (inline storage) and dangles
ref int bad(Small s, isize i) {
    return s.v[i];
}

int main() {
    return 0;
}
