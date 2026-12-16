/*ECE 8903: FPGA Design and Verification*/
#ifndef UTILS_H
#define UTILS_H

#include "xil_types.h"

#define WORDS_PER_BLOCK 4U
#define BYTES_PER_BLOCK 16U

//Psuedorandom Generation
u32 xorshift32(void);
void plaintext_gen(u32 *buffer, u32 num_blocks);
void dma_block_to_bytes(const u32 *block, u8 *output); //Order Bytes

#endif
