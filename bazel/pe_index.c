/* Reads PE TimeDateStamp and SizeOfImage to generate moduleindex headers and clr_debug_resource.bin. */

#ifndef _CRT_SECURE_NO_WARNINGS
#define _CRT_SECURE_NO_WARNINGS
#endif
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

static int read_pe_info(const char *path, uint32_t *out_ts, uint32_t *out_size) {
    FILE *f = fopen(path, "rb");
    if (!f) {
        fprintf(stderr, "pe_index: failed to open %s\n", path);
        return 1;
    }
    unsigned char dos[64];
    if (fread(dos, 1, 64, f) != 64 || dos[0] != 'M' || dos[1] != 'Z') {
        fprintf(stderr, "pe_index: not a PE file: %s\n", path);
        fclose(f);
        return 1;
    }
    uint32_t e_lfanew = (uint32_t)dos[60] | ((uint32_t)dos[61] << 8) |
                        ((uint32_t)dos[62] << 16) | ((uint32_t)dos[63] << 24);
    if (fseek(f, (long)e_lfanew, SEEK_SET) != 0) {
        fprintf(stderr, "pe_index: seek failed: %s\n", path);
        fclose(f);
        return 1;
    }
    unsigned char hdr[84];
    if (fread(hdr, 1, 84, f) != 84 || hdr[0] != 'P' || hdr[1] != 'E' || hdr[2] != 0 || hdr[3] != 0) {
        fprintf(stderr, "pe_index: invalid PE signature: %s\n", path);
        fclose(f);
        return 1;
    }
    *out_ts = (uint32_t)hdr[8] | ((uint32_t)hdr[9] << 8) |
              ((uint32_t)hdr[10] << 16) | ((uint32_t)hdr[11] << 24);
    *out_size = (uint32_t)hdr[80] | ((uint32_t)hdr[81] << 8) |
                ((uint32_t)hdr[82] << 16) | ((uint32_t)hdr[83] << 24);
    fclose(f);
    return 0;
}

static void write_u32_le(FILE *f, uint32_t v) {
    unsigned char b[4] = {
        (unsigned char)(v & 0xFF),
        (unsigned char)((v >> 8) & 0xFF),
        (unsigned char)((v >> 16) & 0xFF),
        (unsigned char)((v >> 24) & 0xFF),
    };
    fwrite(b, 1, 4, f);
}

int main(int argc, char **argv) {
    if (argc == 4 && strcmp(argv[1], "moduleindex") == 0) {
        uint32_t ts = 0, sz = 0;
        if (read_pe_info(argv[2], &ts, &sz) != 0) return 1;
        FILE *out = fopen(argv[3], "wb");
        if (!out) {
            fprintf(stderr, "pe_index: failed to write %s\n", argv[3]);
            return 1;
        }
        fprintf(out, "0x08, 0x%02x, 0x%02x, 0x%02x, 0x%02x, 0x%02x, 0x%02x, 0x%02x, 0x%02x,\n",
                ts & 0xFF, (ts >> 8) & 0xFF, (ts >> 16) & 0xFF, (ts >> 24) & 0xFF,
                sz & 0xFF, (sz >> 8) & 0xFF, (sz >> 16) & 0xFF, (sz >> 24) & 0xFF);
        fclose(out);
        return 0;
    }
    if (argc == 5 && strcmp(argv[1], "debugres") == 0) {
        uint32_t dac_ts = 0, dac_sz = 0, dbi_ts = 0, dbi_sz = 0;
        if (read_pe_info(argv[2], &dac_ts, &dac_sz) != 0) return 1;
        if (read_pe_info(argv[3], &dbi_ts, &dbi_sz) != 0) return 1;
        FILE *out = fopen(argv[4], "wb");
        if (!out) {
            fprintf(stderr, "pe_index: failed to write %s\n", argv[4]);
            return 1;
        }
        static const unsigned char guid[16] = {
            0x0d, 0x76, 0xee, 0xb1, 0x4a, 0x6c, 0x33, 0x45,
            0xba, 0x41, 0x6f, 0x4f, 0x66, 0x1f, 0xab, 0xaf,
        };
        write_u32_le(out, 0);
        fwrite(guid, 1, 16, out);
        write_u32_le(out, dac_ts);
        write_u32_le(out, dac_sz);
        write_u32_le(out, dbi_ts);
        write_u32_le(out, dbi_sz);
        fclose(out);
        return 0;
    }
    fprintf(stderr, "usage:\n  pe_index moduleindex <pe> <out.h>\n  pe_index debugres <dac.dll> <dbi.dll> <out.bin>\n");
    return 1;
}
