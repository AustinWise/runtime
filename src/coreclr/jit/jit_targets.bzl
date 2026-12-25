"""Macro for declaring cross-target CoreCLR JIT shared libraries."""

load("@rules_cc//cc:cc_binary.bzl", "cc_binary")
load("@rules_cc//cc:cc_library.bzl", "cc_library")
load("//bazel:clr_rules.bzl", "base_copts", "base_cxxopts", "base_defines", "clr_feature_defines")

UNDEF_HOST_TARGET = [
    "-UTARGET_64BIT",
    "-UTARGET_APPLE",
    "-UTARGET_ARM64",
    "-UTARGET_OSX",
    "-UTARGET_UNIX",
    "-UOSX_ARM64_ABI",
    "-UUNIX_AMD64_ABI",
    "-UUNIX_AMD64_ABI_ITF",
    "-UFEATURE_EMULATE_SINGLESTEP",
    "-UFEATURE_USE_SOFTWARE_WRITE_WATCH_FOR_GC_HEAP",
    "-UFEATURE_MANUALLY_MANAGED_CARD_BUNDLES",
]

def cross_jit(name, srcs, hdrs, gcinfo_dep, target_defs):
    cc_library(
        name = name + "_lib",
        srcs = srcs,
        hdrs = hdrs,
        copts = base_copts() + UNDEF_HOST_TARGET + [
            "-Isrc/coreclr/jit",
            "-Isrc/coreclr/jit/jitstd",
        ] + ["-D" + d for d in target_defs],
        cxxopts = base_cxxopts() + [
            "-include",
            "src/coreclr/jit/jitpch.h",
            "-Wno-extra-tokens",
        ],
        local_defines = base_defines() + clr_feature_defines() + [
            "JIT_BUILD",
            "SELF_NO_HOST",
            "FEATURE_NO_HOST",
            "PROFILING_SUPPORTED",
            name + "_EXPORTS",
        ],
        textual_hdrs = ["smcommon.cpp"],
        deps = [
            "//bazel:version_files",
            "//src/coreclr/debug:debug_inc",
            "//src/coreclr/dlls/mscorrc",
            gcinfo_dep,
            "//src/coreclr/hosts:hosts_inc",
            "//src/coreclr/inc:clr_inc_headers",
            "//src/coreclr/interpreter:interpreter_inc",
            "//src/coreclr/jitshared:jitshared_headers",
            "//src/coreclr/md:md_inc",
            "//src/coreclr/minipal:coreclrminipal",
            "//src/coreclr/nativeresources:nativeresourcestring",
            "//src/coreclr/pal:pal_headers",
            "//src/native:native_inc",
            "//src/native/minipal",
        ],
        alwayslink = True,
    )

    cc_binary(
        name = "lib" + name + ".dylib",
        additional_linker_inputs = [":clrjit_exports"],
        linkopts = select({
            "//bazel:macos": [
                "-Wl,-headerpad_max_install_names",
                "-Wl,-exported_symbols_list,$(location :clrjit_exports)",
            ],
            "//conditions:default": [],
        }),
        linkshared = True,
        deps = [":" + name + "_lib"],
    )
