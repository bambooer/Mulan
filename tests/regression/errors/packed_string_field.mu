// packed structs cannot directly contain a String (unaligned pointer access)
unit packed_string_field;

packed struct Bad {
    byte tag;
    String s;
}

int main() { return 0; }
