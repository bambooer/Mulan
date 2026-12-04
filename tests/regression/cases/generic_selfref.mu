unit generic_selfref;

use cstd.stdio;

struct Node<T> {
    public T v;
    public Node<T>* next;
}

int main() {
    // SAFETY: the test driver only writes to stdout through C stdio.
    unsafe {
        Node<int> n3 = { 3, null };
        Node<int> n2 = { 2, &n3 };
        Node<int> n1 = { 1, &n2 };
        int sum = 0;
        Node<int>* p = &n1;
        while p != null {
            sum += p->v;
            p = p->next;
        }
        if sum != 6 { printf(c"bad list sum %d\n", sum); return 1; }
        printf(c"selfref ok\n");
    }
    return 0;
}
