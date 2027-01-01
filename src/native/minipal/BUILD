load("@rules_cc//cc:cc_library.bzl", "cc_library")
load("//bazel:clr_rules.bzl", "base_conlyopts", "base_copts", "base_defines")
load("//bazel:configure_header.bzl", "configure_header")

package(default_visibility = ["//visibility:public"])

exports_files([
    "xoshiro128pp.c",
])

# Pure-Bazel replacement for CMake configure.cmake -> minipalconfig.h
# Output into a subdirectory so includes = ["generated"] does NOT add
# src/native/minipal (which contains time.h, strings.h) to -isystem!
configure_header(
    name = "minipalconfig_h",
    out = "generated/minipalconfig.h",
    template = "minipalconfig.h.in",
    values = select({
        "//bazel:macos": {
            "HAVE_ARC4RANDOM_BUF": "1",
            "HAVE_GETRANDOM": "0",
            "HAVE_GETENTROPY": "0",
            "HAVE_GETAUXVAL": "0",
            "HAVE_AUXV_HWCAP_H": "0",
            "HAVE_HWPROBE_H": "0",
            "HAVE_RESOURCE_H": "1",
            "HAVE_O_CLOEXEC": "1",
            "HAVE_SYSCTLBYNAME": "1",
            "HAVE_ELF_AUX_INFO": "0",
            "HAVE_CLOCK_MONOTONIC_COARSE": "0",
            "HAVE_CLOCK_GETTIME_NSEC_NP": "1",
            "HAVE_PTHREAD_CONDATTR_SETCLOCK": "0",
            "HAVE_PTHREAD_ATTR_GET_NP": "0",
            "HAVE_PTHREAD_GETATTR_NP": "0",
            "BIGENDIAN": "0",
            "HAVE_BCRYPT_H": "0",
            "HAVE_FSYNC": "1",
            "HAVE_SCHED_GETAFFINITY": "0",
            "HAVE_PTHREAD_RWLOCK_PREFER_WRITER_NONRECURSIVE_NP": "0",
        },
        "//bazel:linux_x86_64": {
            "HAVE_ARC4RANDOM_BUF": "0",
            "HAVE_GETRANDOM": "1",
            "HAVE_GETENTROPY": "1",
            "HAVE_GETAUXVAL": "1",
            "HAVE_AUXV_HWCAP_H": "0",
            "HAVE_HWPROBE_H": "0",
            "HAVE_RESOURCE_H": "1",
            "HAVE_O_CLOEXEC": "1",
            "HAVE_SYSCTLBYNAME": "0",
            "HAVE_ELF_AUX_INFO": "0",
            "HAVE_CLOCK_MONOTONIC_COARSE": "1",
            "HAVE_CLOCK_GETTIME_NSEC_NP": "0",
            "HAVE_PTHREAD_CONDATTR_SETCLOCK": "1",
            "HAVE_PTHREAD_ATTR_GET_NP": "0",
            "HAVE_PTHREAD_GETATTR_NP": "1",
            "BIGENDIAN": "0",
            "HAVE_BCRYPT_H": "0",
            "HAVE_FSYNC": "1",
            "HAVE_SCHED_GETAFFINITY": "1",
            "HAVE_PTHREAD_RWLOCK_PREFER_WRITER_NONRECURSIVE_NP": "1",
        },
        "//bazel:linux_arm64": {
            "HAVE_ARC4RANDOM_BUF": "0",
            "HAVE_GETRANDOM": "1",
            "HAVE_GETENTROPY": "1",
            "HAVE_GETAUXVAL": "1",
            "HAVE_AUXV_HWCAP_H": "1",
            "HAVE_HWPROBE_H": "0",
            "HAVE_RESOURCE_H": "1",
            "HAVE_O_CLOEXEC": "1",
            "HAVE_SYSCTLBYNAME": "0",
            "HAVE_ELF_AUX_INFO": "0",
            "HAVE_CLOCK_MONOTONIC_COARSE": "1",
            "HAVE_CLOCK_GETTIME_NSEC_NP": "0",
            "HAVE_PTHREAD_CONDATTR_SETCLOCK": "1",
            "HAVE_PTHREAD_ATTR_GET_NP": "0",
            "HAVE_PTHREAD_GETATTR_NP": "1",
            "BIGENDIAN": "0",
            "HAVE_BCRYPT_H": "0",
            "HAVE_FSYNC": "1",
            "HAVE_SCHED_GETAFFINITY": "1",
            "HAVE_PTHREAD_RWLOCK_PREFER_WRITER_NONRECURSIVE_NP": "1",
        },
        "//bazel:windows": {
            "HAVE_ARC4RANDOM_BUF": "0",
            "HAVE_GETRANDOM": "0",
            "HAVE_GETENTROPY": "0",
            "HAVE_GETAUXVAL": "0",
            "HAVE_AUXV_HWCAP_H": "0",
            "HAVE_HWPROBE_H": "0",
            "HAVE_RESOURCE_H": "0",
            "HAVE_O_CLOEXEC": "0",
            "HAVE_SYSCTLBYNAME": "0",
            "HAVE_ELF_AUX_INFO": "0",
            "HAVE_CLOCK_MONOTONIC_COARSE": "0",
            "HAVE_CLOCK_GETTIME_NSEC_NP": "0",
            "HAVE_PTHREAD_CONDATTR_SETCLOCK": "0",
            "HAVE_PTHREAD_ATTR_GET_NP": "0",
            "HAVE_PTHREAD_GETATTR_NP": "0",
            "BIGENDIAN": "0",
            "HAVE_BCRYPT_H": "1",
            "HAVE_FSYNC": "0",
            "HAVE_SCHED_GETAFFINITY": "0",
            "HAVE_PTHREAD_RWLOCK_PREFER_WRITER_NONRECURSIVE_NP": "0",
        },
        "//conditions:default": {},
    }),
)

cc_library(
    name = "minipalconfig",
    hdrs = [":minipalconfig_h"],
    strip_include_prefix = "generated",
)

MINIPAL_HDRS = glob(
    ["**/*.h"],
    exclude = ["minipalconfig.h"],
)

MINIPAL_COMMON_SRCS = [
    "conditionvariable.c",
    "cpufeatures.c",
    "debugger.c",
    "descriptorlimit.c",
    "entrypoints.c",
    "environ.c",
    "fileio.c",
    "getexepath.c",
    "guid.c",
    "instructioncache.c",
    "intrinsics.c",
    "log.c",
    "memorybarrierprocesswide.c",
    "mutex.c",
    "ospagesize.c",
    "random.c",
    "rwlock.c",
    "strings.c",
    "thread.c",
    "time.c",
    "unicodedata.c",
    "utf8.c",
    "xoshiro128pp.c",
]

MINIPAL_UNIX_SRCS = [
    "cgroup.c",
    "cpucount.c",
    "cpuid.c",
    "transportname.c",
]

cc_library(
    name = "minipal_headers",
    hdrs = MINIPAL_HDRS,
    include_prefix = "minipal",
)

cc_library(
    name = "minipal",
    srcs = MINIPAL_COMMON_SRCS + select({
        "//bazel:windows": [],
        "//conditions:default": MINIPAL_UNIX_SRCS,
    }),
    hdrs = MINIPAL_HDRS,
    conlyopts = base_conlyopts(),
    copts = base_copts(),
    include_prefix = "minipal",
    local_defines = base_defines(),
    deps = [
        ":minipalconfig",
        "//src/native:native_inc",
    ],
)

# NativeAOT variant (same sources, no LTO)
cc_library(
    name = "aotminipal",
    srcs = MINIPAL_COMMON_SRCS + select({
        "//bazel:windows": [],
        "//conditions:default": MINIPAL_UNIX_SRCS,
    }),
    hdrs = MINIPAL_HDRS,
    conlyopts = base_conlyopts(),
    copts = base_copts(),
    include_prefix = "minipal",
    local_defines = base_defines(),
    deps = [
        ":minipalconfig",
        "//src/native:native_inc",
    ],
)

# Granular targets preserved for convenience
cc_library(
    name = "types",
    hdrs = ["types.h"],
    include_prefix = "minipal",
)

cc_library(
    name = "log",
    srcs = ["log.c"],
    hdrs = ["log.h"],
    conlyopts = base_conlyopts(),
    copts = base_copts(),
    local_defines = base_defines(),
    deps = [
        ":minipalconfig",
        ":types",
    ],
)
