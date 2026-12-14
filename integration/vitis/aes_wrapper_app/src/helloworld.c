// // /* ECE 8903: FPGA Design and Verification
// //    AES Accelerator: Single-Block Hardware Sanity Test
// #include "xparameters.h"
// #include "xaxidma.h"
// #include "xil_io.h"
// #include "xil_cache.h"
// #include "xstatus.h"
// #include "sleep.h"

// #define DMA_BASEADDR  0x40400000U
// #define KEY_BASEADDR  0x60000000U

// #define KEY0_OFFSET   0x00U
// #define KEY1_OFFSET   0x04U
// #define KEY2_OFFSET   0x08U
// #define KEY3_OFFSET   0x0CU
// #define CTRL_OFFSET   0x10U

// #define GO            0x01U
// #define FLUSH         0x02U
// #define BLOCK_BYTES   16U

// static XAxiDma dma;

// // Variables accessible through XSDB
// volatile u32 test_status = 0;

// u32 plaintext[4] __attribute__((aligned(32))) = {
//     0xCCDDEEFF,
//     0x8899AABB,
//     0x44556677,
//     0x00112233
// };

// volatile u32 ciphertext[4] __attribute__((aligned(32))) = {0};

// // Custom Key GPIO driver
// void program_key(void)
// {
//     Xil_Out32(KEY_BASEADDR + CTRL_OFFSET, FLUSH);

//     Xil_Out32(KEY_BASEADDR + KEY0_OFFSET, 0x00010203);
//     Xil_Out32(KEY_BASEADDR + KEY1_OFFSET, 0x04050607);
//     Xil_Out32(KEY_BASEADDR + KEY2_OFFSET, 0x08090A0B);
//     Xil_Out32(KEY_BASEADDR + KEY3_OFFSET, 0x0C0D0E0F);

//     Xil_Out32(KEY_BASEADDR + CTRL_OFFSET, GO);

//     __asm__ volatile ("dsb sy" ::: "memory");

//     usleep(10);
// }

// int main(void)
// {
//     XAxiDma_Config *cfg;
//     int status;
//     int timeout = 100000;

//     Xil_DCacheDisable();

//     // STEP 1: Initialize DMA
//     test_status = 1;

// #ifdef SDT
//     cfg = XAxiDma_LookupConfig(DMA_BASEADDR);
// #else
//     cfg = XAxiDma_LookupConfig(XPAR_AXIDMA_0_DEVICE_ID);
// #endif

//     if (cfg == NULL) {
//         test_status = 0xE1;
//         while (1);
//     }

//     status = XAxiDma_CfgInitialize(&dma, cfg);

//     if (status != XST_SUCCESS || XAxiDma_HasSg(&dma)) {
//         test_status = 0xE2;
//         while (1);
//     }

//     XAxiDma_IntrDisable(&dma, XAXIDMA_IRQ_ALL_MASK,
//                        XAXIDMA_DMA_TO_DEVICE);

//     XAxiDma_IntrDisable(&dma, XAXIDMA_IRQ_ALL_MASK,
//                        XAXIDMA_DEVICE_TO_DMA);

//     // STEP 2: Program Key
//     test_status = 2;

//     program_key();

//     // STEP 3: Prepare receiver
//     test_status = 3;

//     status = XAxiDma_SimpleTransfer(
//         &dma,
//         (UINTPTR)ciphertext,
//         BLOCK_BYTES,
//         XAXIDMA_DEVICE_TO_DMA
//     );

//     if (status != XST_SUCCESS) {
//         test_status = 0xE3;
//         while (1);
//     }

//     // STEP 4: Send plaintext
//     test_status = 4;

//     status = XAxiDma_SimpleTransfer(
//         &dma,
//         (UINTPTR)plaintext,
//         BLOCK_BYTES,
//         XAXIDMA_DMA_TO_DEVICE
//     );

//     if (status != XST_SUCCESS) {
//         test_status = 0xE4;
//         while (1);
//     }

//     // STEP 5: Wait for DMA completion
//     test_status = 5;

//     while (XAxiDma_Busy(&dma, XAXIDMA_DMA_TO_DEVICE) ||
//            XAxiDma_Busy(&dma, XAXIDMA_DEVICE_TO_DMA)) {

//         if (--timeout == 0) {
//             test_status = 0xE5;
//             while (1);
//         }

//         usleep(1);
//     }

//     // STEP 6: Verify ciphertext
//     if (ciphertext[3] == 0x69C4E0D8 &&
//         ciphertext[2] == 0x6A7B0430 &&
//         ciphertext[1] == 0xD8CDB780 &&
//         ciphertext[0] == 0x70B4C55A) {

//         test_status = 0x600D;
//     } else {
//         test_status = 0xBAD;
//     }

//     // Remain here for XSDB inspection
//     while (1);

//     return 0;
// }