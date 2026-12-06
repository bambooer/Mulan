unit unsafe_safety_comment_missing;

int main() {
    int x = 1;
    unsafe {
        return x;
    }
}
