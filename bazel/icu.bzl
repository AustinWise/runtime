"""Repository rule to expose system/Homebrew ICU4C headers for System.Globalization.Native."""

def _local_icu_impl(repository_ctx):
    candidates = [
        "/opt/homebrew/opt/icu4c/include",
        "/usr/local/opt/icu4c/include",
        "/usr/include",
    ]
    icu_include = None
    for path in candidates:
        if repository_ctx.path(path + "/unicode/uversion.h").exists:
            icu_include = path
            break

    if icu_include:
        repository_ctx.symlink(icu_include + "/unicode", "include/unicode")
        repository_ctx.file("BUILD.bazel", """
load("@rules_cc//cc:cc_library.bzl", "cc_library")

cc_library(
    name = "icu_headers",
    hdrs = glob(["include/unicode/**/*.h"]),
    includes = ["include"],
    visibility = ["//visibility:public"],
)
""")
    else:
        repository_ctx.file("BUILD.bazel", """
load("@rules_cc//cc:cc_library.bzl", "cc_library")

cc_library(
    name = "icu_headers",
    visibility = ["//visibility:public"],
)
""")

local_icu = repository_rule(
    implementation = _local_icu_impl,
    local = True,
)

def _icu_ext_impl(module_ctx):
    local_icu(name = "local_icu")

icu_ext = module_extension(
    implementation = _icu_ext_impl,
)
