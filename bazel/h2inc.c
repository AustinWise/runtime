/* C to MASM include file translator (pure-C replacement for CMake h2inc()). */

#ifndef _CRT_SECURE_NO_WARNINGS
#define _CRT_SECURE_NO_WARNINGS
#endif
#include <ctype.h>
#include <stdbool.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

static char *read_all(const char *path, size_t *out_len) {
    FILE *f = fopen(path, "rb");
    if (!f) {
        fprintf(stderr, "h2inc: failed to open %s\n", path);
        exit(1);
    }
    fseek(f, 0, SEEK_END);
    long sz = ftell(f);
    if (sz < 0) sz = 0;
    fseek(f, 0, SEEK_SET);
    char *buf = (char *)malloc((size_t)sz + 1);
    if (!buf) {
        fprintf(stderr, "h2inc: out of memory\n");
        exit(1);
    }
    size_t n = sz > 0 ? fread(buf, 1, (size_t)sz, f) : 0;
    buf[n] = '\0';
    fclose(f);
    *out_len = n;
    return buf;
}

static bool is_ident_char(char c) {
    return isalnum((unsigned char)c) || c == '_';
}

static bool is_hex_digit(char c) {
    return isxdigit((unsigned char)c) != 0;
}

static bool has_hex_literal(const char *s) {
    for (const char *p = s; *p; p++) {
        if (p[0] == '0' && p[1] == 'x' && is_hex_digit(p[2])) {
            return true;
        }
    }
    return false;
}

static bool has_decimal_literal(const char *s) {
    for (const char *p = s; *p; p++) {
        if (isdigit((unsigned char)*p)) return true;
        if (*p == '-' && isdigit((unsigned char)p[1])) return true;
    }
    return false;
}

static bool has_non_hex_letters(const char *s) {
    for (const char *p = s; *p; p++) {
        if ((*p >= 'G' && *p <= 'Z') || (*p >= 'g' && *p <= 'z')) {
            return true;
        }
    }
    return false;
}

static void write_hex_converted(FILE *out, const char *s) {
    const char *p = s;
    while (*p) {
        if (p[0] == '0' && p[1] == 'x' && is_hex_digit(p[2])) {
            fputc('0', out);
            p += 2;
            while (is_hex_digit(*p)) {
                fputc(*p++, out);
            }
            fputc('h', out);
        } else {
            fputc(*p++, out);
        }
    }
}

static void write_dec_converted(FILE *out, const char *s) {
    const char *p = s;
    while (*p) {
        if ((*p == '-' && isdigit((unsigned char)p[1])) || isdigit((unsigned char)*p)) {
            if (*p == '-') fputc(*p++, out);
            while (isdigit((unsigned char)*p)) {
                fputc(*p++, out);
            }
            fputc('t', out);
        } else {
            fputc(*p++, out);
        }
    }
}

static void strip_comments_and_trim(char *val) {
    /* Strip // comments */
    char *p = strstr(val, "//");
    if (p) *p = '\0';

    /* Strip /* ... *\/ comments */
    while ((p = strstr(val, "/*")) != NULL) {
        char *end = strstr(p + 2, "*/");
        if (!end) {
            *p = '\0';
            break;
        }
        memmove(p, end + 2, strlen(end + 2) + 1);
    }

    size_t len = strlen(val);
    while (len > 0 && (val[len - 1] == ' ' || val[len - 1] == '\t' || val[len - 1] == '\r')) {
        val[--len] = '\0';
    }
}

static void process_file(const char *filepath, FILE *out) {
    size_t len = 0;
    char *content = read_all(filepath, &len);

    /* Extract directory part */
    const char *last_slash = strrchr(filepath, '/');
    const char *last_bslash = strrchr(filepath, '\\');
    const char *sep = last_slash > last_bslash ? last_slash : last_bslash;
    size_t dir_len = sep ? (size_t)(sep - filepath) : 0;

    fprintf(out, "// File start: %s\n", filepath);

    size_t pos = 0;
    while (pos < len) {
        size_t start = pos;
        while (pos < len && content[pos] != '\n') pos++;
        size_t line_end = pos;
        if (pos < len && content[pos] == '\n') pos++;
        if (line_end > start && content[line_end - 1] == '\r') line_end--;

        size_t line_len = line_end - start;
        char *line = (char *)malloc(line_len + 1);
        memcpy(line, content + start, line_len);
        line[line_len] = '\0';

        const char *p = line;
        while (*p == ' ') p++;

        /* Ignore ^ *# pragma */
        if (strncmp(p, "# pragma", 8) == 0) {
            free(line);
            continue;
        }

        /* Handle ^ *# *include *"(.*)" */
        if (*p == '#') {
            const char *q = p + 1;
            while (*q == ' ') q++;
            if (strncmp(q, "include", 7) == 0) {
                const char *r = q + 7;
                while (*r == ' ') r++;
                if (*r == '"') {
                    const char *inc_start = r + 1;
                    const char *inc_end = strchr(inc_start, '"');
                    if (inc_end) {
                        size_t inc_len = (size_t)(inc_end - inc_start);
                        char *inc_path = (char *)malloc(dir_len + 1 + inc_len + 1);
                        if (dir_len > 0) {
                            memcpy(inc_path, filepath, dir_len);
                            inc_path[dir_len] = '/';
                            memcpy(inc_path + dir_len + 1, inc_start, inc_len);
                            inc_path[dir_len + 1 + inc_len] = '\0';
                        } else {
                            memcpy(inc_path, inc_start, inc_len);
                            inc_path[inc_len] = '\0';
                        }
                        process_file(inc_path, out);
                        free(inc_path);
                        free(line);
                        continue;
                    }
                }
            }
        }

        /* Handle ^ *#define +([0-9A-Za-z_()]+) *(.*) */
        if (strncmp(p, "#define", 7) == 0 && p[7] == ' ') {
            const char *q = p + 7;
            while (*q == ' ') q++;
            const char *name_start = q;
            while (*q && (is_ident_char(*q) || *q == '(' || *q == ')')) q++;
            size_t name_len = (size_t)(q - name_start);
            if (name_len > 0 && memchr(name_start, '(', name_len) == NULL) {
                while (*q == ' ') q++;
                char *val = (char *)malloc(strlen(q) + 1);
                strcpy(val, q);
                strip_comments_and_trim(val);

                if (has_hex_literal(val)) {
                    fwrite(name_start, 1, name_len, out);
                    fputs(" EQU ", out);
                    write_hex_converted(out, val);
                    fputc('\n', out);
                } else if (has_decimal_literal(val) && (!has_non_hex_letters(val) || strchr(val, '(') != NULL)) {
                    fwrite(name_start, 1, name_len, out);
                    fputs(" EQU ", out);
                    write_dec_converted(out, val);
                    fputc('\n', out);
                } else {
                    fwrite(name_start, 1, name_len, out);
                    fputs(" TEXTEQU <", out);
                    fputs(val, out);
                    fputs(">\n", out);
                }
                free(val);
            }
        }

        fputs(line, out);
        fputc('\n', out);
        free(line);
    }

    fprintf(out, "// File end: %s\n", filepath);
    free(content);
}

int main(int argc, char **argv) {
    if (argc != 3) {
        fprintf(stderr, "usage: h2inc <input.h> <output.tmp>\n");
        return 1;
    }
    FILE *out = fopen(argv[2], "wb");
    if (!out) {
        fprintf(stderr, "h2inc: failed to open output %s\n", argv[2]);
        return 1;
    }
    process_file(argv[1], out);
    fclose(out);
    return 0;
}
