/* CMake configure_file() emulator for Bazel (portable ISO C11, zero external deps).
 *
 * Supports:
 *   - #cmakedefine01 VAR
 *   - #cmakedefine VAR [VALUE...]
 *   - @VAR@ and ${VAR} substitutions
 */

#ifndef _CRT_SECURE_NO_WARNINGS
#define _CRT_SECURE_NO_WARNINGS
#endif
#include <ctype.h>
#include <stdbool.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

typedef struct {
    char *key;
    char *val;
} Entry;

typedef struct {
    Entry *items;
    size_t count;
    size_t cap;
} Table;

static void table_add(Table *t, char *key, char *val) {
    if (t->count == t->cap) {
        size_t ncap = t->cap ? t->cap * 2 : 64;
        Entry *nitems = (Entry *)realloc(t->items, ncap * sizeof(Entry));
        if (!nitems) {
            fprintf(stderr, "out of memory\n");
            exit(1);
        }
        t->items = nitems;
        t->cap = ncap;
    }
    t->items[t->count].key = key;
    t->items[t->count].val = val;
    t->count++;
}

static const char *table_get(const Table *t, const char *key, size_t key_len) {
    for (size_t i = 0; i < t->count; i++) {
        if (strlen(t->items[i].key) == key_len && memcmp(t->items[i].key, key, key_len) == 0) {
            return t->items[i].val;
        }
    }
    return NULL;
}

static bool equals_ci(const char *a, size_t alen, const char *b) {
    size_t blen = strlen(b);
    if (alen != blen) return false;
    for (size_t i = 0; i < alen; i++) {
        if (toupper((unsigned char)a[i]) != toupper((unsigned char)b[i])) {
            return false;
        }
    }
    return true;
}

static bool ends_with_ci(const char *s, size_t slen, const char *suffix) {
    size_t suflen = strlen(suffix);
    if (slen < suflen) return false;
    return equals_ci(s + (slen - suflen), suflen, suffix);
}

static bool is_truthy(const char *val) {
    if (!val) return false;
    while (*val && isspace((unsigned char)*val)) val++;
    size_t len = strlen(val);
    while (len > 0 && isspace((unsigned char)val[len - 1])) len--;
    if (len == 0) return false;
    if (equals_ci(val, len, "0") ||
        equals_ci(val, len, "OFF") ||
        equals_ci(val, len, "NO") ||
        equals_ci(val, len, "FALSE") ||
        equals_ci(val, len, "N") ||
        equals_ci(val, len, "IGNORE") ||
        equals_ci(val, len, "NOTFOUND") ||
        ends_with_ci(val, len, "-NOTFOUND")) {
        return false;
    }
    return true;
}

static bool is_ident_char(char c) {
    return isalnum((unsigned char)c) || c == '_';
}

static void write_substituted(FILE *out, const char *s, size_t len, const Table *t, bool at_only) {
    size_t i = 0;
    while (i < len) {
        if (s[i] == '@') {
            size_t j = i + 1;
            while (j < len && is_ident_char(s[j])) j++;
            if (j > i + 1 && j < len && s[j] == '@') {
                const char *val = table_get(t, s + i + 1, j - (i + 1));
                if (val) fputs(val, out);
                i = j + 1;
                continue;
            }
        } else if (!at_only && s[i] == '$' && i + 1 < len && s[i + 1] == '{') {
            size_t j = i + 2;
            while (j < len && is_ident_char(s[j])) j++;
            if (j > i + 2 && j < len && s[j] == '}') {
                const char *val = table_get(t, s + i + 2, j - (i + 2));
                if (val) fputs(val, out);
                i = j + 1;
                continue;
            }
        }
        fputc((unsigned char)s[i], out);
        i++;
    }
}

static void load_values_file(const char *path, Table *t) {
    FILE *f = fopen(path, "rb");
    if (!f) {
        fprintf(stderr, "failed to open values file: %s\n", path);
        exit(1);
    }
    unsigned long klen = 0, vlen = 0;
    while (fscanf(f, "%lu %lu", &klen, &vlen) == 2) {
        int c = fgetc(f);
        if (c == '\r') c = fgetc(f);
        if (c != '\n') {
            fprintf(stderr, "malformed values file header\n");
            exit(1);
        }
        char *key = (char *)malloc(klen + 1);
        char *val = (char *)malloc(vlen + 1);
        if (!key || !val) {
            fprintf(stderr, "out of memory\n");
            exit(1);
        }
        if (klen > 0 && fread(key, 1, klen, f) != klen) {
            fprintf(stderr, "unexpected EOF reading key\n");
            exit(1);
        }
        key[klen] = '\0';
        if (vlen > 0 && fread(val, 1, vlen, f) != vlen) {
            fprintf(stderr, "unexpected EOF reading value\n");
            exit(1);
        }
        val[vlen] = '\0';
        c = fgetc(f);
        if (c == '\r') c = fgetc(f);
        table_add(t, key, val);
    }
    fclose(f);
}

static char *read_all(const char *path, size_t *out_len) {
    FILE *f = fopen(path, "rb");
    if (!f) {
        fprintf(stderr, "failed to open template: %s\n", path);
        exit(1);
    }
    fseek(f, 0, SEEK_END);
    long sz = ftell(f);
    if (sz < 0) sz = 0;
    fseek(f, 0, SEEK_SET);
    char *buf = (char *)malloc((size_t)sz + 1);
    if (!buf) {
        fprintf(stderr, "out of memory\n");
        exit(1);
    }
    size_t n = sz > 0 ? fread(buf, 1, (size_t)sz, f) : 0;
    buf[n] = '\0';
    fclose(f);
    *out_len = n;
    return buf;
}

static void process_line(FILE *out, const char *line, size_t len, const Table *t, bool at_only) {
    size_t indent = 0;
    while (indent < len && (line[indent] == ' ' || line[indent] == '\t')) indent++;

    const char *p = line + indent;
    size_t rem = len - indent;

    const char *kw01 = "#cmakedefine01";
    const size_t kw01_len = 14;
    if (rem > kw01_len && memcmp(p, kw01, kw01_len) == 0 &&
        (p[kw01_len] == ' ' || p[kw01_len] == '\t')) {
        size_t pos = kw01_len;
        while (pos < rem && (p[pos] == ' ' || p[pos] == '\t')) pos++;
        size_t var_start = pos;
        while (pos < rem && is_ident_char(p[pos])) pos++;
        if (pos > var_start) {
            const char *val = table_get(t, p + var_start, pos - var_start);
            fwrite(line, 1, indent, out);
            fputs("#define ", out);
            fwrite(p + var_start, 1, pos - var_start, out);
            fputs(is_truthy(val) ? " 1" : " 0", out);
            fwrite(p + pos, 1, rem - pos, out);
            return;
        }
    }

    const char *kwd = "#cmakedefine";
    const size_t kwd_len = 12;
    if (rem > kwd_len && memcmp(p, kwd, kwd_len) == 0 &&
        (p[kwd_len] == ' ' || p[kwd_len] == '\t')) {
        size_t pos = kwd_len;
        while (pos < rem && (p[pos] == ' ' || p[pos] == '\t')) pos++;
        size_t var_start = pos;
        while (pos < rem && is_ident_char(p[pos])) pos++;
        if (pos > var_start) {
            const char *val = table_get(t, p + var_start, pos - var_start);
            fwrite(line, 1, indent, out);
            if (is_truthy(val)) {
                fputs("#define ", out);
                fwrite(p + var_start, 1, pos - var_start, out);
                write_substituted(out, p + pos, rem - pos, t, false);
            } else {
                fputs("/* #undef ", out);
                fwrite(p + var_start, 1, pos - var_start, out);
                fputs(" */", out);
            }
            return;
        }
    }

    write_substituted(out, line, len, t, at_only);
}

int main(int argc, char **argv) {
    const char *template_path = NULL;
    const char *output_path = NULL;
    const char *values_file = NULL;
    bool at_only = false;

    for (int i = 1; i < argc; i++) {
        if (strcmp(argv[i], "--template") == 0 && i + 1 < argc) {
            template_path = argv[++i];
        } else if (strcmp(argv[i], "--output") == 0 && i + 1 < argc) {
            output_path = argv[++i];
        } else if (strcmp(argv[i], "--values-file") == 0 && i + 1 < argc) {
            values_file = argv[++i];
        } else if (strcmp(argv[i], "--at-only") == 0) {
            at_only = true;
        } else {
            fprintf(stderr, "unknown argument: %s\n", argv[i]);
            return 1;
        }
    }

    if (!template_path || !output_path || !values_file) {
        fprintf(stderr, "usage: configure_header --template T --output O --values-file V [--at-only]\n");
        return 1;
    }

    Table table = {0};
    load_values_file(values_file, &table);

    size_t content_len = 0;
    char *content = read_all(template_path, &content_len);

    FILE *out = fopen(output_path, "wb");
    if (!out) {
        fprintf(stderr, "failed to open output: %s\n", output_path);
        return 1;
    }

    size_t pos = 0;
    while (pos < content_len) {
        size_t start = pos;
        while (pos < content_len && content[pos] != '\n') pos++;
        size_t line_end = pos;
        bool has_lf = (pos < content_len && content[pos] == '\n');
        bool has_cr = (line_end > start && content[line_end - 1] == '\r');
        if (has_cr) line_end--;
        process_line(out, content + start, line_end - start, &table, at_only);
        if (has_cr) fputc('\r', out);
        if (has_lf) {
            fputc('\n', out);
            pos++;
        }
    }

    fclose(out);
    free(content);
    for (size_t i = 0; i < table.count; i++) {
        free(table.items[i].key);
        free(table.items[i].val);
    }
    free(table.items);
    return 0;
}
