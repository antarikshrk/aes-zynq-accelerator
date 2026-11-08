#include <stdio.h>
#include <stdint.h>
#include <string.h>
#include "aes.h"

static void hex_to_bytes(const char *hex, uint8_t *out) {
    for (int i = 0; i < 16; i++)
        sscanf(hex + 2 * i, "%2hhx", &out[i]);
}

int main(int argc, char **argv) {
    if (argc < 2) {
        printf("usage: %s vectors.txt [more.txt ...]\n", argv[0]);
        return 1;
    }

    int total = 0, fails = 0;
    for (int f = 1; f < argc; f++) {
        FILE *fp = fopen(argv[f], "r");
        if (!fp) {
            printf("cannot open %s\n", argv[f]);
            return 1;
        }

        char k[64], p[64], c[64];
        while (fscanf(fp, "%32s %32s %32s", k, p, c) == 3) {
            uint8_t key[16], buf[16], exp[16];
            hex_to_bytes(k, key);
            hex_to_bytes(p, buf);
            hex_to_bytes(c, exp);

            struct AES_ctx ctx;
            AES_init_ctx(&ctx, key);
            AES_ECB_encrypt(&ctx, buf);

            total++;
            if (memcmp(buf, exp, 16) != 0) {
                fails++;
                printf("MISMATCH %s key=%s pt=%s\n", argv[f], k, p);
            }
        }
        fclose(fp);
    }

    printf("%d vectors checked, %d mismatches\n", total, fails);
    return fails != 0;
}
