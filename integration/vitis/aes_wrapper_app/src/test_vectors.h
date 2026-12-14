#pragma once
#include "xil_types.h"
typedef struct { u32 key[4]; u32 blocks; } test_t;
static const test_t tests[] = {
    { {0x00010203, 0x04050607, 0x08090A0B, 0x0C0D0E0F}, 1000 },
    { {0x2B7E1516, 0x28AED2A6, 0xABF71588, 0x09CF4F3C}, 10 },
    { {0xFFFFFFFF, 0xFFFFFFFF, 0xFFFFFFFF, 0xFFFFFFFF}, 512 },
    { {0x00000000, 0x00000000, 0x00000000, 0x00000000}, 1023 },
};
#define NUM_TESTS (sizeof(tests) / sizeof(tests[0]))
