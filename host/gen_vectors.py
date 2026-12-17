
#ECE 8903: FPGA Design and Verification
#Generate C Header file from tests.txt
import sys

tests_file = sys.argv[1]
header_file = sys.argv[2]

rows = []

with open(tests_file) as f:
    for line in f:
        if not line.strip():
            continue

        key, blocks = line.split() #For each Line, get the Key and Block Count

        #Convert the Key to 4 32-bit Words
        words = []

        for i in range(0, 32, 8):
            words.append("0x" + key[i:i+8])

        key_words = ", ".join(words)
        rows.append(f"    {{{{{key_words}}}, {blocks}}},")

#Write to the Header File -> integration\vitis\aes_wrapper_app\src\test_vectors.h
with open(header_file, "w") as f:
    f.write("""#pragma once
#include "xil_types.h"

typedef struct {
    u32 key[4];
    u32 blocks;
} test_t;

static const test_t tests[] = {
""")

    f.write("\n".join(rows))
    f.write("\n};\n")
    f.write("#define NUM_TESTS (sizeof(tests) / sizeof(tests[0]))\n")

print(f"Generated {len(rows)} tests")