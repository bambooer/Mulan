use cstd.stdint;

int main() {
    int8_t a = 1;
    uint8_t b = 2;
    int16_t c = 3;
    uint16_t d = 4;
    int32_t e = 5;
    uint32_t f = 6;
    int64_t g = 7;
    uint64_t h = 8;
    intptr_t i = 9;
    uintptr_t j = 10;
    if (sizeof(int8_t) != 1) { return 1; }
    if (sizeof(uint16_t) != 2) { return 2; }
    if (sizeof(int32_t) != 4) { return 3; }
    if (sizeof(uint64_t) != 8) { return 4; }
    if (sizeof(intptr_t) != sizeof(isize)) { return 5; }
    if (a + (b as int8_t) + c + (d as int16_t) != 10) { return 6; }
    if (e + (f as int32_t) + g + (h as int64_t) != 26) { return 7; }
    if ((i as int) + (j as int) != 19) { return 8; }
    return 0;
}
