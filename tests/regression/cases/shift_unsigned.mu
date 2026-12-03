// `>>` on an unsigned type must be a logical shift, performed at the declared width (`byte >> 1` is
// an i8 shift), and the constant folder must agree with the instruction the backend emits. Signed
// types keep the arithmetic shift.
unit shift_unsigned;

use cstd.stdio;

// Folded at compile time: these go through the constant path, not the backend.
const uint  CU = 0x8B0B0000;      // top bit set
const int   CI = -1000;
const ulong CL = 1ul << 63;
const byte  CB = 200;

int main() {
    // SAFETY: the test driver only writes to stdout through C stdio.
    unsafe {
        int si = -1000;
        byte b = 200;
        ushort s = 40000;
        uint u = 0x8B0B0000;
        ulong l = (1 as ulong) << 63;
        printf(c"runtime int=%d byte=%u ushort=%u uint=%u ulong=%llu\n",
               si >> 3, (b >> 1) as uint, (s >> 8) as uint, u >> 16, l >> 4);

        uint cu = 0x8B0B0000;
        cu >>= 16u;
        ulong cl = (1 as ulong) << 63;
        cl >>= 60ul;
        int si2 = -64;
        si2 >>= 2;
        printf(c"compound uint=%u ulong=%llu int=%d\n", cu, cl, si2);

        printf(c"const uint=%u int=%d ulong=%llu byte=%u\n",
               CU >> 16, CI >> 3, (CL >> 4) as ulong, (CB >> 1) as uint);
    }
    return 0;
}
