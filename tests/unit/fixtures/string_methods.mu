int size_of(String s) {
    return s.length() as int;
}

int main() {
    String a = "hello";
    String b = "";
    int empty = 1 if b.is_empty() else 0;
    int not_empty = 1 if not a.is_empty() else 0;
    return size_of(a) - 5 + empty + not_empty - 2;
}
