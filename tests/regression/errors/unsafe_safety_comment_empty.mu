unit unsafe_safety_comment_empty;

int main() {
    int x = 1;
    // SAFETY:
    unsafe {
        return x;
    }
}
