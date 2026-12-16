/*ECE 8903: FPGA Design and Verification*/
#include "utils.h"
#include <stdlib.h>
#include "xstatus.h"
#include <string.h>

static u32 state = 0x12345678U; //Initial State

u32 xorshift32(void)
{
    state ^= state << 13;
    state ^= state >> 17;
    state ^= state << 5;

    return state;
}

void plaintext_gen(u32 *buffer, u32 num_blocks)
{
    for (u32 i = 0; i < num_blocks; i++)
    {
        for (u32 j = 0; j < WORDS_PER_BLOCK; j++)
        {
            buffer[i * WORDS_PER_BLOCK + (3 - j)] =
                xorshift32();
        }
    }
}

void dma_block_to_bytes(const u32 *block, u8 *output)
{
    for (u32 i = 0; i < WORDS_PER_BLOCK; i++)
    {
        u32 word = block[3 - i];

        output[i * 4 + 0] = (u8)(word >> 24);
        output[i * 4 + 1] = (u8)(word >> 16);
        output[i * 4 + 2] = (u8)(word >> 8);
        output[i * 4 + 3] = (u8)(word);
    }
}
