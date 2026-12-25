#!/usr/bin/env python3
"""CMake configure_file() emulator for Bazel (no CMake dependency).

Supports:
  - #cmakedefine01 VAR
  - #cmakedefine VAR [VALUE...]
  - @VAR@ and ${VAR} substitutions
"""

import argparse
import json
import re
import sys

CMAKE_TRUTHY_FALSE = {"", "0", "OFF", "NO", "FALSE", "N", "IGNORE", "NOTFOUND"}


def is_truthy(val):
    if val is None:
        return False
    s = str(val).strip()
    if s.upper() in CMAKE_TRUTHY_FALSE or s.upper().endswith("-NOTFOUND"):
        return False
    return True


def substitute_vars(text, values):
    def repl_at(m):
        key = m.group(1)
        return str(values.get(key, ""))

    def repl_brace(m):
        key = m.group(1)
        return str(values.get(key, ""))

    text = re.sub(r"@([A-Za-z0-9_]+)@", repl_at, text)
    text = re.sub(r"\$\{([A-Za-z0-9_]+)\}", repl_brace, text)
    return text


def process_line(line, values, at_only=False):
    m01 = re.match(r"^(\s*)#cmakedefine01\s+([A-Za-z0-9_]+)(.*)$", line)
    if m01:
        indent, var, trailing = m01.group(1), m01.group(2), m01.group(3)
        bit = "1" if is_truthy(values.get(var)) else "0"
        return f"{indent}#define {var} {bit}{trailing}"

    md = re.match(r"^(\s*)#cmakedefine\s+([A-Za-z0-9_]+)(.*)$", line)
    if md:
        indent, var, rest = md.group(1), md.group(2), md.group(3)
        if is_truthy(values.get(var)):
            expanded_rest = substitute_vars(rest, values)
            return f"{indent}#define {var}{expanded_rest}"
        return f"{indent}/* #undef {var} */"

    if at_only:
        return re.sub(r"@([A-Za-z0-9_]+)@", lambda m: str(values.get(m.group(1), "")), line)
    return substitute_vars(line, values)


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--template", required=True)
    parser.add_argument("--output", required=True)
    parser.add_argument("--values-json", required=True)
    parser.add_argument("--at-only", action="store_true")
    args = parser.parse_args()

    values = json.loads(args.values_json)
    with open(args.template, "r", encoding="utf-8") as f:
        lines = f.read().splitlines(keepends=True)

    out_lines = []
    for line in lines:
        ending = ""
        if line.endswith("\r\n"):
            body, ending = line[:-2], "\r\n"
        elif line.endswith("\n"):
            body, ending = line[:-1], "\n"
        else:
            body = line
        out_lines.append(process_line(body, values, at_only=args.at_only) + ending)

    with open(args.output, "w", encoding="utf-8") as f:
        f.writelines(out_lines)


if __name__ == "__main__":
    sys.exit(main())
