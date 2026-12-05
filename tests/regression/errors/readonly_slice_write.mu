unit readonly_slice_write; int main() { int[3] a = {1,2,3}; const int[] rs = a; rs[0] = 2; return 0; }
