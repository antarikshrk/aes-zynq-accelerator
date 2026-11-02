/*ECE 8903: FPGA Design and Verification
aes_dpi.c: Uses third_party/aes.c and third_party/aes.h Adapated from tiny-aes Github (Pasted in the README) 
*/
#include <stdint.h>
#include <string.h>
#include "aes.h"
#define   AES128
#define   ECB

//AES DPI-C Function
void aes_dpi_encrypt(const uint8_t key[16], const uint8_t plaintext[16], uint8_t ciphertext[16]){
    struct AES_ctx ctx;
    AES_init_ctx(&ctx, key);
    memcpy(ciphertext, plaintext, 16);
    AES_ECB_encrypt(&ctx, ciphertext);
};

