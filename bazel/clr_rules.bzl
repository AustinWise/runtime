"""Shared compiler flags, feature defines, and codegen rules for CoreCLR & src/native."""

load("@rules_cc//cc:cc_library.bzl", "cc_library")
load("//bazel:configure_header.bzl", "configure_header")

# ---------------------------------------------------------------------------
# Common compiler flags matching eng/native/configurecompiler.cmake
# ---------------------------------------------------------------------------

def base_defines():
    """Defines common to all native targets (minipal, containers, pal, coreclr)."""
    return select({
        "//bazel:config_debug": [
            "DEBUG",
            "_DEBUG",
            "_DBG",
            "BUILDENV_DEBUG=1",
            "URTBLDENV_FRIENDLY=Debug",
            "DISABLE_CONTRACTS",
        ],
        "//bazel:config_checked": [
            "DEBUG",
            "_DEBUG",
            "_DBG",
            "BUILDENV_DEBUG=1",
            "URTBLDENV_FRIENDLY=Checked",
            "DISABLE_CONTRACTS",
        ],
        "//bazel:config_release": [
            "NDEBUG",
            "URTBLDENV_FRIENDLY=Release",
            "DISABLE_CONTRACTS",
        ],
    }) + select({
        "//bazel:osx_arm64": [
            "HOST_64BIT",
            "HOST_APPLE",
            "HOST_ARM64",
            "HOST_OSX",
            "HOST_UNIX",
            "TARGET_64BIT",
            "TARGET_APPLE",
            "TARGET_ARM64",
            "TARGET_OSX",
            "TARGET_UNIX",
            "LSE_INSTRUCTIONS_ENABLED_BY_DEFAULT",
            "_DARWIN_C_SOURCE",
            "_XOPEN_SOURCE",
            "__DARWIN_NON_CANCELABLE=1",
            "_FILE_OFFSET_BITS=64",
            "_TIME_BITS=64",
            "COMPILER_SUPPORTS_W_RESERVED_IDENTIFIER",
            "FEATURE_MULTITHREADING",
        ],
        "//bazel:osx_x86_64": [
            "HOST_64BIT",
            "HOST_APPLE",
            "HOST_AMD64",
            "HOST_OSX",
            "HOST_UNIX",
            "TARGET_64BIT",
            "TARGET_APPLE",
            "TARGET_AMD64",
            "TARGET_OSX",
            "TARGET_UNIX",
            "_DARWIN_C_SOURCE",
            "_XOPEN_SOURCE",
            "__DARWIN_NON_CANCELABLE=1",
            "_FILE_OFFSET_BITS=64",
            "_TIME_BITS=64",
            "COMPILER_SUPPORTS_W_RESERVED_IDENTIFIER",
            "FEATURE_MULTITHREADING",
        ],
        "//bazel:linux_x86_64": [
            "HOST_64BIT",
            "HOST_AMD64",
            "HOST_LINUX",
            "HOST_UNIX",
            "TARGET_64BIT",
            "TARGET_AMD64",
            "TARGET_LINUX",
            "TARGET_UNIX",
            "_GNU_SOURCE",
            "_FILE_OFFSET_BITS=64",
            "FEATURE_MULTITHREADING",
        ],
        "//bazel:linux_arm64": [
            "HOST_64BIT",
            "HOST_ARM64",
            "HOST_LINUX",
            "HOST_UNIX",
            "TARGET_64BIT",
            "TARGET_ARM64",
            "TARGET_LINUX",
            "TARGET_UNIX",
            "_GNU_SOURCE",
            "_FILE_OFFSET_BITS=64",
            "FEATURE_MULTITHREADING",
        ],
        "//conditions:default": [
            "FEATURE_MULTITHREADING",
        ],
    })

def base_copts():
    """C/C++ compiler flags common to native targets."""
    return select({
        "//bazel:macos": [
            "-fPIC",
            "-Wall",
            "-Wno-null-conversion",
            "-fno-omit-frame-pointer",
            "-fno-strict-overflow",
            "-fno-strict-aliasing",
            "-fstack-protector-strong",
            "-Wno-unused-variable",
            "-Wno-unused-value",
            "-Wno-unused-function",
            "-Wno-tautological-compare",
            "-Wno-unknown-pragmas",
            "-Wimplicit-fallthrough",
            "-Wno-unused-but-set-variable",
            "-ffp-contract=off",
            "-Wno-unknown-warning-option",
            "-Wno-unused-private-field",
            "-Wno-constant-logical-operand",
            "-Wno-pragma-pack",
            "-Wno-incompatible-ms-struct",
            "-Wno-reserved-identifier",
            "-Wno-unsafe-buffer-usage",
            "-Wno-single-bit-bitfield-constant-conversion",
            "-Wno-cast-function-type-strict",
            "-Wno-switch-default",
            "-fsigned-char",
            "-fvisibility=hidden",
            "-ffunction-sections",
            "-fdata-sections",
        ],
        "//bazel:linux": [
            "-fPIC",
            "-Wall",
            "-fno-omit-frame-pointer",
            "-fno-strict-overflow",
            "-fno-strict-aliasing",
            "-fstack-protector-strong",
            "-Wno-unused-variable",
            "-Wno-unused-value",
            "-Wno-unused-function",
            "-Wno-unknown-pragmas",
            "-Wno-unknown-warning-option",
            "-fsigned-char",
            "-fvisibility=hidden",
            "-ffunction-sections",
            "-fdata-sections",
        ],
        "//conditions:default": [],
    }) + select({
        "//bazel:osx_arm64": ["-mcpu=apple-m1"],
        "//conditions:default": [],
    })

def base_conlyopts():
    return select({
        "//bazel:windows": [],
        "//conditions:default": ["-std=gnu11"],
    })

def base_cxxopts():
    return select({
        "//bazel:windows": [],
        "//conditions:default": [
            "-std=gnu++17",
            "-fno-rtti",
            "-Wno-invalid-offsetof",
            "-Wno-nontrivial-memaccess",
            "-Wno-null-arithmetic",
        ],
    })

def clr_feature_defines():
    """CoreCLR feature defines matching src/coreclr/clrdefinitions.cmake."""
    return [
        "DEBUGGING_SUPPORTED",
        "FEATURE_CACHED_INTERFACE_DISPATCH",
        "FEATURE_CODE_VERSIONING",
        "FEATURE_COLD_R2R_CODE",
        "FEATURE_COLLECTIBLE_TYPES",
        "FEATURE_COMWRAPPERS",
        "FEATURE_CORECLR",
        "FEATURE_CORECLR_FLUSH_INSTRUCTION_CACHE_TO_PROTECT_STUB_READS",
        "FEATURE_DBGIPC_TRANSPORT_DI",
        "FEATURE_DBGIPC_TRANSPORT_VM",
        "FEATURE_DEFAULT_INTERFACES",
        "FEATURE_DYNAMIC_CODE_COMPILED",
        "FEATURE_EVENT_TRACE",
        "FEATURE_GCGENANALYSIS",
        "FEATURE_HIJACK",
        "FEATURE_HOST_TRACE",
        "FEATURE_INPROC_CRASHREPORT",
        "FEATURE_INTERPRETER",
        "FEATURE_JAVAMARSHAL",
        "FEATURE_JIT_UNWIND_INFO",
        "FEATURE_MANUALLY_MANAGED_CARD_BUNDLES",
        "FEATURE_MAP_THUNKS_FROM_IMAGE",
        "FEATURE_METADATA_PERSISTENCE",
        "FEATURE_METADATA_UPDATER",
        "FEATURE_MULTICOREJIT",
        "FEATURE_OBJCMARSHAL",
        "FEATURE_PAL_ANSI",
        "FEATURE_PERFMAP",
        "FEATURE_PERFTRACING",
        "FEATURE_PGO",
        "FEATURE_READYTORUN",
        "FEATURE_REJIT",
        "FEATURE_REMAP_FUNCTION",
        "FEATURE_REMOTE_PROC_MEM",
        "FEATURE_STANDALONE_GC",
        "FEATURE_SVR_GC",
        "FEATURE_SYMDIFF",
        "FEATURE_TIERED_COMPILATION",
        "FEATURE_USE_ASM_GC_WRITE_BARRIERS",
        "FEATURE_USE_SOFTWARE_WRITE_WATCH_FOR_GC_HEAP",
        "FEATURE_VIRTUAL_STUB_DISPATCH",
        "PROFILING_SUPPORTED_DATA",
        "UNICODE",
        "_UNICODE",
        "_SECURE_SCL=0",
        "__STDC_FORMAT_MACROS",
    ] + select({
        "//bazel:osx_arm64": [
            "OSX_ARM64_ABI",
            "FEATURE_EMULATE_SINGLESTEP",
        ],
        "//bazel:linux_arm64": [
            "FEATURE_EMULATE_SINGLESTEP",
        ],
        "//bazel:osx_x86_64": [
            "UNIX_AMD64_ABI",
            "UNIX_AMD64_ABI_ITF",
        ],
        "//bazel:linux_x86_64": [
            "UNIX_AMD64_ABI",
            "UNIX_AMD64_ABI_ITF",
        ],
        "//conditions:default": [],
    }) + select({
        "//bazel:config_debug": ["WRITE_BARRIER_CHECK"],
        "//bazel:config_checked": ["WRITE_BARRIER_CHECK"],
        "//conditions:default": [],
    })

# ---------------------------------------------------------------------------
# Version files rule (_version.c, _version.h, runtime_version.h)
# ---------------------------------------------------------------------------

def version_files(name):
    """Creates _version.c, _version.h, runtime_version.h matching eng/native/version."""
    native.genrule(
        name = name + "_gen",
        outs = [
            "_version.c",
            "_version.h",
            "runtime_version.h",
        ],
        cmd = """
cat << 'EOF' > $(location _version.c)
static char sccsid[] __attribute__((used, retain)) = "@(#)Version 42.42.42.42424";
EOF

cat << 'EOF' > $(location _version.h)
#ifndef VER_COMPANYNAME_STR
#define VER_COMPANYNAME_STR         ".NET Foundation"
#endif
#ifndef VER_FILEDESCRIPTION_STR
#define VER_FILEDESCRIPTION_STR     ".NET Runtime"
#endif
#ifndef VER_INTERNALNAME_STR
#define VER_INTERNALNAME_STR        VER_FILEDESCRIPTION_STR
#endif
#ifndef VER_ORIGINALFILENAME_STR
#define VER_ORIGINALFILENAME_STR    VER_FILEDESCRIPTION_STR
#endif
#ifndef VER_PRODUCTNAME_STR
#define VER_PRODUCTNAME_STR         ".NET"
#endif
#undef VER_PRODUCTVERSION
#define VER_PRODUCTVERSION          00,00,00,00000
#undef VER_PRODUCTVERSION_STR
#define VER_PRODUCTVERSION_STR      "0.0.0"
#undef VER_FILEVERSION
#define VER_FILEVERSION             00,00,00,00000
#undef VER_FILEVERSION_STR
#define VER_FILEVERSION_STR         "00,00,00,00000"
#ifndef VER_LEGALCOPYRIGHT_STR
#define VER_LEGALCOPYRIGHT_STR      ".NET Foundation"
#endif
#ifndef VER_DEBUG
#define VER_DEBUG                   0
#endif
EOF

cat << 'EOF' > $(location runtime_version.h)
#define RuntimeAssemblyMajorVersion 12
#define RuntimeAssemblyMinorVersion 0

#define RuntimeFileMajorVersion 42
#define RuntimeFileMinorVersion 42
#define RuntimeFileBuildVersion 42
#define RuntimeFileRevisionVersion 42424

#define RuntimeProductMajorVersion 12
#define RuntimeProductMinorVersion 0
#define RuntimeProductPatchVersion 0

#define RuntimeProductVersion 12.0.0-dev
EOF
""",
    )

    cc_library(
        name = name,
        srcs = ["_version.c"],
        hdrs = [
            "_version.h",
            "runtime_version.h",
        ],
        includes = ["."],
        textual_hdrs = ["_version.c"],
    )

# ---------------------------------------------------------------------------
# Export symbol list generation (eng/native/generateexportedsymbols.sh)
# ---------------------------------------------------------------------------

def generate_exports(name, src, out):
    """Generates a macOS/Unix linker exported symbols list from a .src/.def file."""
    native.genrule(
        name = name,
        srcs = [
            src,
            "//eng/native:generateexportedsymbols.sh",
        ],
        outs = [out],
        cmd = "$(location //eng/native:generateexportedsymbols.sh) $(location " + src + ") > $@",
    )

# ---------------------------------------------------------------------------
# Native string resource table generation (processrc.sh)
# ---------------------------------------------------------------------------

def native_resources(name, rc_file, target_name, hdrs = [], includes = [], defines = []):
    """Preprocesses a Windows .rc file and converts STRINGTABLE into C++ via processrc.sh."""
    inc_flags = " ".join(["-I" + inc for inc in includes])
    def_flags = " ".join(["-D" + d for d in defines])
    native.genrule(
        name = name + "_gen",
        srcs = [
            rc_file,
            "//src/coreclr/nativeresources:processrc.sh",
        ] + hdrs,
        outs = [target_name + ".cpp"],
        cmd = (
            "clang -E -P -x c -DRC_INVOKED " + def_flags + " " + inc_flags +
            " $(location " + rc_file + ") > $(@D)/" + target_name + ".rc.i && " +
            "$(location //src/coreclr/nativeresources:processrc.sh) $(@D)/" +
            target_name + ".rc.i " + target_name + " > $@"
        ),
    )

# ---------------------------------------------------------------------------
# Eventing source generation (src/coreclr/scripts/EventDataGenerator.cs)
# ---------------------------------------------------------------------------

def event_data_gen(name, flavor, provider, manifest, exclusions, outs, inclusion_list = None, stub_eventpipe = False):
    """Runs EventDataGenerator.cs using the repo's .dotnet/dotnet SDK."""
    srcs = [
        "//src/coreclr/scripts:EventDataGenerator.cs",
        manifest,
        exclusions,
    ]
    extra_args = ""
    if inclusion_list:
        srcs.append(inclusion_list)
        extra_args += " --inclusion-list $(location " + inclusion_list + ")"
    if stub_eventpipe:
        extra_args += " --stub-eventpipe"

    native.genrule(
        name = name,
        srcs = srcs,
        outs = outs,
        cmd = (
            "REPO_ROOT=\"$$(dirname $$(dirname $$(dirname $$(dirname $$(realpath $(location //src/coreclr/scripts:EventDataGenerator.cs))))))\" && " +
            "DOTNET=\"$$REPO_ROOT/.dotnet/dotnet\"; " +
            "if [ ! -x \"$$DOTNET\" ]; then DOTNET=\"$$(which dotnet)\"; fi; " +
            "OUTDIR=\"$(RULEDIR)/eventgen_" + name + "\"; " +
            "mkdir -p \"$$OUTDIR\" && " +
            "DOTNET_CLI_HOME=/tmp/dotnet_bazel_home DOTNET_NOLOGO=1 DOTNET_SKIP_FIRST_TIME_EXPERIENCE=1 " +
            "\"$$DOTNET\" run --file $(location //src/coreclr/scripts:EventDataGenerator.cs) -c Release -- " +
            "--flavor " + flavor + " --provider " + provider +
            " --manifest $(location " + manifest + ")" +
            " --exclusion-list $(location " + exclusions + ")" +
            " --output \"$$OUTDIR\"" + extra_args + " && " +
            "cp -R \"$$OUTDIR\"/* $(RULEDIR)/"
        ),
        local = True,
    )

# ---------------------------------------------------------------------------
# cDAC contract descriptor (stub by default, matching CMake fallback)
# ---------------------------------------------------------------------------

def cdac_descriptor(name, contract_name, export_visible = False):
    """Generates contractconfiguration.h and compiles contractdescriptorstub.c."""
    cfg_dir = "cdac_" + name
    configure_header(
        name = name + "_config_h",
        out = cfg_dir + "/contractconfiguration.h",
        template = "//src/coreclr/debug/datadescriptor-shared:contractconfiguration.h.in",
        values = {
            "POINTER_DATA_NAME": contract_name + "PointerData",
            "CONTRACT_NAME": contract_name,
            "EXPORT_CONTRACT": "1" if export_visible else "0",
        },
    )

    cc_library(
        name = name + "_config",
        hdrs = [":" + name + "_config_h"],
        strip_include_prefix = cfg_dir,
    )

    cc_library(
        name = name,
        srcs = ["//src/coreclr/debug/datadescriptor-shared:contractdescriptorstub.c"],
        conlyopts = base_conlyopts(),
        copts = base_copts(),
        local_defines = base_defines() + clr_feature_defines(),
        deps = [
            ":" + name + "_config",
            "//src/coreclr/debug/datadescriptor-shared:datadescriptor_inc",
        ],
        alwayslink = True,
    )

