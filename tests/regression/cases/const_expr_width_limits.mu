unit const_expr_width_limits;

const int Negative = -2147483648;
const int Shifted = 1 << 30;
const uint UShifted = 1u << 31;
const ulong ULong = 1ul << 63;
const long Long = 1L << 62;
const bool Compared = -1L < 1u;

int main() {
    if (Negative != -2147483648) { return 1; }
    if (Shifted != 1073741824) { return 2; }
    if ((UShifted as long) != 2147483648L) { return 3; }
    if (ULong != 0x8000000000000000UL) { return 4; }
    if (Long != 4611686018427387904L) { return 5; }
    if (not Compared) { return 6; }
    return 0;
}
