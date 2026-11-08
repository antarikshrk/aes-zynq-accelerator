#include <stdint.h>
#include "svdpi.h"
#include "aes.h"

static void vec_to_bytes(const svBitVecVal *v, uint8_t *b) {
    for (int i = 0; i < 16; i++)
        b[i] = (v[3 - i / 4] >> (24 - 8 * (i % 4))) & 0xff;
}

static void bytes_to_vec(const uint8_t *b, svBitVecVal *v) {
    for (int w = 0; w < 4; w++)
        v[3 - w] = ((uint32_t)b[4 * w] << 24) | ((uint32_t)b[4 * w + 1] << 16) |
                   ((uint32_t)b[4 * w + 2] << 8) | (uint32_t)b[4 * w + 3];
}

void aes_dpi_encrypt(const svBitVecVal *key, const svBitVecVal *pt, svBitVecVal *ct) {
    uint8_t k[16], buf[16];
    struct AES_ctx ctx;

    vec_to_bytes(key, k);
    vec_to_bytes(pt, buf);
    AES_init_ctx(&ctx, k);
    AES_ECB_encrypt(&ctx, buf);
    bytes_to_vec(buf, ct);
}
