/*ECE 8903: FPGA Design and Verification*/
#ifndef DMA_DRIVER_H
#define DMA_DRIVER_H

#include "xil_types.h"

int dma_init(void); //Initialize the DMA Hardware
int dma_receive(u32 *buffer, u32 length); //Configure S2MM Destination/Length
int dma_transmit(const u32 *buffer, u32 length); //Configure MM2S Source/Length
int dma_wait(void); //Wait for both Channels to Complete

#endif