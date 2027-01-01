"""Shared compiler flags, feature defines, and codegen rules for CoreCLR & src/native."""

load("@local_win_sdk//:defs.bzl", "APPDATA", "DOTNET_EXE", "LOCALAPPDATA", "MSVC_BIN", "MSVC_INCLUDE", "USERPROFILE", "WIN_SDK_BIN", "WIN_SDK_INCLUDES", "WORKSPACE_ROOT")
load("@rules_cc//cc:cc_library.bzl", "cc_library")
load("@rules_cc//cc:find_cc_toolchain.bzl", "find_cc_toolchain", "use_cc_toolchain")
load("@rules_cc//cc/common:cc_common.bzl", "cc_common")
load("@rules_cc//cc/common:cc_info.bzl", "CcInfo")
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
        "//bazel:windows_x86_64": [
            "HOST_64BIT",
            "HOST_AMD64",
            "HOST_WINDOWS",
            "TARGET_64BIT",
            "TARGET_AMD64",
            "TARGET_WINDOWS",
            "WIN32",
            "_WIN32",
            "WINVER=0x0602",
            "_WIN32_WINNT=0x0602",
            "WIN32_LEAN_AND_MEAN",
            "_CRT_SECURE_NO_WARNINGS",
            "_FILE_OFFSET_BITS=64",
            "_TIME_BITS=64",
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
        "//bazel:windows": [
            "/nologo",
            "/W4",
            "/Oi",
            "/Oy-",
            "/Zp8",
            "/Gy",
            "/fp:precise",
            "/Zc:strictStrings",
            "/Zc:wchar_t",
            "/Zc:inline",
            "/Zc:forScope",
            "/source-charset:utf-8",
            "/wd4065",
            "/wd4100",
            "/wd4127",
            "/wd4131",
            "/wd4189",
            "/wd4200",
            "/wd4201",
            "/wd4206",
            "/wd4239",
            "/wd4245",
            "/wd4291",
            "/wd4310",
            "/wd4324",
            "/wd4366",
            "/wd4456",
            "/wd4457",
            "/wd4458",
            "/wd4459",
            "/wd4463",
            "/wd4505",
            "/wd4702",
            "/wd4706",
            "/wd4733",
            "/wd4815",
            "/wd4838",
            "/wd4918",
            "/wd4960",
            "/wd4961",
            "/wd5105",
            "/wd5205",
        ],
        "//conditions:default": [],
    }) + select({
        "//bazel:osx_arm64": ["-mcpu=apple-m1"],
        "//bazel:osx_x86_64": ["-mcx16"],
        "//bazel:linux_x86_64": ["-mcx16"],
        "//bazel:windows_x86_64": ["/arch:SSE4.2"],
        "//conditions:default": [],
    }) + select({
        "//bazel:windows_checked": ["/O2"],
        "//bazel:config_checked": ["-O2"],
        "//conditions:default": [],
    })

def force_include(header):
    """Cross-platform forced header include (-include on Clang/GCC, /FI on MSVC)."""
    return select({
        "//bazel:windows": ["/FI" + header],
        "//conditions:default": ["-include", header],
    })

def iquote(path):
    """Cross-platform quote include dir (-iquote on Clang/GCC, /I on MSVC)."""
    return select({
        "//bazel:windows": ["/I" + path],
        "//conditions:default": ["-iquote", path],
    })

def base_conlyopts():
    return select({
        "//bazel:windows": [],
        "//conditions:default": ["-std=gnu11"],
    })

def base_cxxopts():
    return select({
        "//bazel:windows": [
            "/std:c++17",
            "/GR-",
            "/EHa",
        ],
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
        "FEATURE_CODE_VERSIONING",
        "FEATURE_COLD_R2R_CODE",
        "FEATURE_COLLECTIBLE_TYPES",
        "FEATURE_COMWRAPPERS",
        "FEATURE_CORECLR",
        "FEATURE_CORECLR_FLUSH_INSTRUCTION_CACHE_TO_PROTECT_STUB_READS",
        "FEATURE_DEFAULT_INTERFACES",
        "FEATURE_DYNAMIC_CODE_COMPILED",
        "FEATURE_EVENT_TRACE",
        "FEATURE_GCGENANALYSIS",
        "FEATURE_HIJACK",
        "FEATURE_HOST_TRACE",
        "FEATURE_INTERPRETER",
        "FEATURE_JAVAMARSHAL",
        "FEATURE_JIT_UNWIND_INFO",
        "FEATURE_MANUALLY_MANAGED_CARD_BUNDLES",
        "FEATURE_METADATA_PERSISTENCE",
        "FEATURE_METADATA_UPDATER",
        "FEATURE_MULTICOREJIT",
        "FEATURE_PERFTRACING",
        "FEATURE_PGO",
        "FEATURE_READYTORUN",
        "FEATURE_REJIT",
        "FEATURE_REMAP_FUNCTION",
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
        "//bazel:windows_x86_64": [
            "NOMINMAX",
            "OUT_OF_PROCESS_SETTHREADCONTEXT",
            "FEATURE_COMINTEROP",
            "FEATURE_COMINTEROP_APARTMENT_SUPPORT",
            "FEATURE_COMINTEROP_UNMANAGED_ACTIVATION",
            "FEATURE_IJW",
            "FEATURE_INTEROP_DEBUGGING",
            "FEATURE_VARARGS",
            "FEATURE_ISYM_READER",
            "FEATURE_TYPEEQUIVALENCE",
            "FEATURE_DATABREAKPOINT",
            "FEATURE_SPECIAL_USER_MODE_APC",
            "UNIX_AMD64_ABI_ITF",
        ],
        "//bazel:osx_arm64": [
            "OSX_ARM64_ABI",
            "FEATURE_EMULATE_SINGLESTEP",
            "FEATURE_DBGIPC_TRANSPORT_DI",
            "FEATURE_DBGIPC_TRANSPORT_VM",
            "FEATURE_INPROC_CRASHREPORT",
            "FEATURE_MAP_THUNKS_FROM_IMAGE",
            "FEATURE_OBJCMARSHAL",
            "FEATURE_PAL_ANSI",
            "FEATURE_PERFMAP",
            "FEATURE_REMOTE_PROC_MEM",
        ],
        "//bazel:osx_x86_64": [
            "UNIX_AMD64_ABI",
            "UNIX_AMD64_ABI_ITF",
            "FEATURE_DBGIPC_TRANSPORT_DI",
            "FEATURE_DBGIPC_TRANSPORT_VM",
            "FEATURE_INPROC_CRASHREPORT",
            "FEATURE_MAP_THUNKS_FROM_IMAGE",
            "FEATURE_OBJCMARSHAL",
            "FEATURE_PAL_ANSI",
            "FEATURE_PERFMAP",
            "FEATURE_REMOTE_PROC_MEM",
        ],
        "//bazel:linux_arm64": [
            "FEATURE_EMULATE_SINGLESTEP",
            "FEATURE_DBGIPC_TRANSPORT_DI",
            "FEATURE_DBGIPC_TRANSPORT_VM",
            "FEATURE_INPROC_CRASHREPORT",
            "FEATURE_PAL_ANSI",
            "FEATURE_PERFMAP",
            "FEATURE_REMOTE_PROC_MEM",
        ],
        "//bazel:linux_x86_64": [
            "UNIX_AMD64_ABI",
            "UNIX_AMD64_ABI_ITF",
            "FEATURE_DBGIPC_TRANSPORT_DI",
            "FEATURE_DBGIPC_TRANSPORT_VM",
            "FEATURE_INPROC_CRASHREPORT",
            "FEATURE_PAL_ANSI",
            "FEATURE_PERFMAP",
            "FEATURE_REMOTE_PROC_MEM",
        ],
        "//conditions:default": [],
    }) + select({
        "//bazel:config_debug": [
            "FEATURE_CACHED_INTERFACE_DISPATCH",
            "WRITE_BARRIER_CHECK",
        ],
        "//bazel:config_checked": [
            "FEATURE_CACHED_INTERFACE_DISPATCH",
            "WRITE_BARRIER_CHECK",
        ],
        "//conditions:default": [],
    })

# ---------------------------------------------------------------------------
# Version files rule (_version.c, _version.h, runtime_version.h)
# ---------------------------------------------------------------------------

_VERSION_C_CONTENT = """\
#ifndef _MSC_VER
static char sccsid[] __attribute__((used, retain)) = "@(#)Version 42.42.42.42424";
#else
static const char sccsid[] = "@(#)Version 42.42.42.42424";
#endif
"""

_VERSION_H_CONTENT = """\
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
"""

_RUNTIME_VERSION_H_CONTENT = """\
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
"""

def _version_files_gen_impl(ctx):
    ctx.actions.write(output = ctx.outputs.version_c, content = _VERSION_C_CONTENT)
    ctx.actions.write(output = ctx.outputs.version_h, content = _VERSION_H_CONTENT)
    ctx.actions.write(output = ctx.outputs.runtime_version_h, content = _RUNTIME_VERSION_H_CONTENT)
    return [DefaultInfo(files = depset([
        ctx.outputs.version_c,
        ctx.outputs.version_h,
        ctx.outputs.runtime_version_h,
    ]))]

_version_files_gen = rule(
    implementation = _version_files_gen_impl,
    attrs = {},
    outputs = {
        "version_c": "_version.c",
        "version_h": "_version.h",
        "runtime_version_h": "runtime_version.h",
    },
)

def version_files(name):
    """Creates _version.c, _version.h, runtime_version.h matching eng/native/version."""
    _version_files_gen(name = name + "_gen")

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
# Windows MASM (ml64.exe) assembly rule
# ---------------------------------------------------------------------------

def _masm_library_impl(ctx):
    if not ctx.files.srcs:
        return [
            DefaultInfo(files = depset()),
            CcInfo(),
        ]

    cc_toolchain = find_cc_toolchain(ctx)
    feature_configuration = cc_common.configure_features(
        ctx = ctx,
        cc_toolchain = cc_toolchain,
        requested_features = ctx.features,
        unsupported_features = ctx.disabled_features,
    )

    ml64 = MSVC_BIN + "/ml64.exe"
    lib_exe = MSVC_BIN + "/lib.exe"

    all_headers = [ctx.files.hdrs]
    include_dirs = []
    for inc in ctx.attr.includes:
        pkg = ctx.label.package
        if inc == ".":
            include_dirs.append(pkg if pkg else ".")
            include_dirs.append(ctx.bin_dir.path + "/" + pkg if pkg else ctx.bin_dir.path)
        else:
            p = (pkg + "/" + inc) if pkg else inc
            include_dirs.append(p)
            include_dirs.append(ctx.bin_dir.path + "/" + p)

    for dep in ctx.attr.deps:
        if CcInfo in dep:
            cc_ctx = dep[CcInfo].compilation_context
            all_headers.append(cc_ctx.headers.to_list())
            for d in cc_ctx.includes.to_list():
                include_dirs.append(d)
            for d in cc_ctx.quote_includes.to_list():
                include_dirs.append(d)
            for d in cc_ctx.system_includes.to_list():
                include_dirs.append(d)

    seen_inc = {}
    unique_incs = []
    for d in include_dirs:
        if d and d not in seen_inc:
            seen_inc[d] = True
            unique_incs.append(d)

    flat_headers = []
    for hlist in all_headers:
        flat_headers.extend(hlist)
    header_depset = depset(flat_headers)

    objs = []
    for src in ctx.files.srcs:
        base = src.basename
        if base.endswith(".asm"):
            base = base[:-4]
        obj = ctx.actions.declare_file(ctx.label.name + "_objs/" + base + ".obj")
        objs.append(obj)

        args = ctx.actions.args()
        args.add("/nologo")
        args.add("/c")
        args.add("/Zi")
        args.add("/Cp")
        args.add("/Cx")
        args.add("/W0")
        for inc in unique_incs:
            args.add("/I" + inc)
        for d in ctx.attr.defines:
            args.add("/D" + d)
        for opt in ctx.attr.copts:
            args.add(opt)
        args.add("/Fo" + obj.path)
        args.add(src.path)

        ctx.actions.run(
            executable = ml64,
            arguments = [args],
            inputs = depset([src], transitive = [header_depset]),
            outputs = [obj],
            mnemonic = "MasmAssemble",
            progress_message = "Assembling %{input}",
        )

    out_lib = ctx.actions.declare_file(ctx.label.name + ".lib")
    lib_args = ctx.actions.args()
    lib_args.add("/nologo")
    lib_args.add("/OUT:" + out_lib.path)
    for obj in objs:
        lib_args.add(obj.path)

    ctx.actions.run(
        executable = lib_exe,
        arguments = [lib_args],
        inputs = objs,
        outputs = [out_lib],
        mnemonic = "MasmArchive",
        progress_message = "Archiving MASM objects %{output}",
    )

    library_to_link = cc_common.create_library_to_link(
        actions = ctx.actions,
        feature_configuration = feature_configuration,
        cc_toolchain = cc_toolchain,
        static_library = out_lib,
        alwayslink = ctx.attr.alwayslink,
    )
    linker_input = cc_common.create_linker_input(
        owner = ctx.label,
        libraries = depset([library_to_link]),
    )
    linking_context = cc_common.create_linking_context(
        linker_inputs = depset([linker_input]),
    )

    return [
        DefaultInfo(files = depset([out_lib])),
        OutputGroupInfo(objs = depset(objs)),
        CcInfo(linking_context = linking_context),
    ]

masm_library = rule(
    implementation = _masm_library_impl,
    attrs = {
        "srcs": attr.label_list(allow_files = [".asm"]),
        "hdrs": attr.label_list(allow_files = True),
        "includes": attr.string_list(),
        "defines": attr.string_list(),
        "copts": attr.string_list(),
        "deps": attr.label_list(providers = [CcInfo]),
        "alwayslink": attr.bool(default = False),
    },
    toolchains = use_cc_toolchain(),
    fragments = ["cpp"],
)

# ---------------------------------------------------------------------------
# Windows .def file preprocessing (cl.exe /EP /P /TC /Fi<out>)
# ---------------------------------------------------------------------------

def _preprocess_def_impl(ctx):
    out = ctx.outputs.out
    cl_exe = MSVC_BIN + "/cl.exe"

    all_headers = list(ctx.files.hdrs)
    include_dirs = []
    for inc in ctx.attr.includes:
        pkg = ctx.label.package
        p = pkg if inc == "." else ((pkg + "/" + inc) if pkg else inc)
        include_dirs.append(p)
        include_dirs.append(ctx.bin_dir.path + "/" + p)
    for dep in ctx.attr.deps:
        if CcInfo in dep:
            cc_ctx = dep[CcInfo].compilation_context
            all_headers.extend(cc_ctx.headers.to_list())
            include_dirs.extend(cc_ctx.includes.to_list())
            include_dirs.extend(cc_ctx.quote_includes.to_list())
            include_dirs.extend(cc_ctx.system_includes.to_list())

    args = ctx.actions.args()
    args.add("/nologo")
    args.add("/EP")
    args.add("/P")
    args.add("/TP" if ctx.attr.lang == "cpp" else "/TC")
    for inc in include_dirs:
        if inc:
            args.add("/I" + inc)
    for d in ctx.attr.defines:
        args.add("/D" + d)
    args.add("/Fi" + out.path)
    args.add(ctx.file.src.path)

    sys_inc = ";".join(WIN_SDK_INCLUDES + ([MSVC_INCLUDE] if MSVC_INCLUDE else []))
    ctx.actions.run(
        executable = cl_exe,
        arguments = [args],
        inputs = depset([ctx.file.src] + all_headers),
        outputs = [out],
        env = {"INCLUDE": sys_inc},
        mnemonic = "PreprocessDef",
        progress_message = "Preprocessing DEF %{output}",
    )
    return [DefaultInfo(files = depset([out]))]

preprocess_def = rule(
    implementation = _preprocess_def_impl,
    attrs = {
        "src": attr.label(allow_single_file = True, mandatory = True),
        "out": attr.output(mandatory = True),
        "hdrs": attr.label_list(allow_files = True),
        "includes": attr.string_list(),
        "defines": attr.string_list(),
        "deps": attr.label_list(providers = [CcInfo]),
        "lang": attr.string(default = "c", values = ["c", "cpp"]),
    },
)

# ---------------------------------------------------------------------------
# Windows .rc resource compilation (rc.exe -> .res linked via CcInfo)
# ---------------------------------------------------------------------------

def _win_rc_impl(ctx):
    out_res = ctx.actions.declare_file(ctx.label.name + ".res")
    rc_exe = WIN_SDK_BIN + "/rc.exe"

    all_headers = list(ctx.files.hdrs)
    include_dirs = []
    for inc in ctx.attr.includes:
        pkg = ctx.label.package
        p = pkg if inc == "." else ((pkg + "/" + inc) if pkg else inc)
        include_dirs.append(p)
        include_dirs.append(ctx.bin_dir.path + "/" + p)
    for dep in ctx.attr.deps:
        if CcInfo in dep:
            cc_ctx = dep[CcInfo].compilation_context
            all_headers.extend(cc_ctx.headers.to_list())
            include_dirs.extend(cc_ctx.includes.to_list())
            include_dirs.extend(cc_ctx.quote_includes.to_list())
            include_dirs.extend(cc_ctx.system_includes.to_list())

    args = ctx.actions.args()
    args.add("/nologo")
    for inc in include_dirs:
        if inc:
            args.add("/i", inc)
    for d in ctx.attr.defines:
        args.add("/d", d)
    args.add("/fo", out_res.path)
    args.add(ctx.file.src.path)

    sys_inc = ";".join(WIN_SDK_INCLUDES + ([MSVC_INCLUDE] if MSVC_INCLUDE else []))
    ctx.actions.run(
        executable = rc_exe,
        arguments = [args],
        inputs = depset([ctx.file.src] + all_headers),
        outputs = [out_res],
        env = {"INCLUDE": sys_inc},
        mnemonic = "WinRcCompile",
        progress_message = "Compiling resource %{input}",
    )

    linker_input = cc_common.create_linker_input(
        owner = ctx.label,
        additional_inputs = depset([out_res]),
        user_link_flags = [out_res.path],
    )
    linking_context = cc_common.create_linking_context(
        linker_inputs = depset([linker_input]),
    )

    return [
        DefaultInfo(files = depset([out_res])),
        CcInfo(linking_context = linking_context),
    ]

win_rc = rule(
    implementation = _win_rc_impl,
    attrs = {
        "src": attr.label(allow_single_file = True, mandatory = True),
        "hdrs": attr.label_list(allow_files = True),
        "includes": attr.string_list(),
        "defines": attr.string_list(),
        "deps": attr.label_list(providers = [CcInfo]),
        "lang": attr.string(default = "c", values = ["c", "cpp"]),
    },
)

# ---------------------------------------------------------------------------
# Pure-Starlark text file generation (replaces bash cat << 'EOF' genrules)
# ---------------------------------------------------------------------------

def _text_file_impl(ctx):
    out = ctx.outputs.out
    ctx.actions.write(output = out, content = ctx.attr.content)
    return [DefaultInfo(files = depset([out]))]

text_file = rule(
    implementation = _text_file_impl,
    attrs = {
        "out": attr.output(mandatory = True),
        "content": attr.string(mandatory = True),
    },
)

# ---------------------------------------------------------------------------
# Windows h2inc + cl.exe preprocess rule (e.g. asmconstants.h -> AsmConstants.inc)
# ---------------------------------------------------------------------------

def _h2inc_impl(ctx):
    out = ctx.outputs.out
    tmp = ctx.actions.declare_file(ctx.label.name + ".tmp")

    ctx.actions.run(
        executable = ctx.executable._h2inc_tool,
        arguments = [ctx.file.src.path, tmp.path],
        inputs = depset([ctx.file.src] + ctx.files.hdrs),
        outputs = [tmp],
        mnemonic = "H2Inc",
        progress_message = "Translating %{input} with h2inc",
    )

    cl_exe = MSVC_BIN + "/cl.exe"
    all_headers = list(ctx.files.hdrs)
    include_dirs = []
    for inc in ctx.attr.includes:
        pkg = ctx.label.package
        p = pkg if inc == "." else ((pkg + "/" + inc) if pkg else inc)
        include_dirs.append(p)
        include_dirs.append(ctx.bin_dir.path + "/" + p)
    for dep in ctx.attr.deps:
        if CcInfo in dep:
            cc_ctx = dep[CcInfo].compilation_context
            all_headers.extend(cc_ctx.headers.to_list())
            include_dirs.extend(cc_ctx.includes.to_list())
            include_dirs.extend(cc_ctx.quote_includes.to_list())
            include_dirs.extend(cc_ctx.system_includes.to_list())

    args = ctx.actions.args()
    args.add("/nologo")
    args.add("/P")
    args.add("/EP")
    args.add("/TC")
    for inc in include_dirs:
        if inc:
            args.add("/I" + inc)
    for d in ctx.attr.defines:
        args.add("/D" + d)
    args.add("/Fi" + out.path)
    args.add(tmp.path)

    sys_inc = ";".join(WIN_SDK_INCLUDES + ([MSVC_INCLUDE] if MSVC_INCLUDE else []))
    ctx.actions.run(
        executable = cl_exe,
        arguments = [args],
        inputs = depset([tmp] + all_headers),
        outputs = [out],
        env = {"INCLUDE": sys_inc},
        mnemonic = "H2IncPreprocess",
        progress_message = "Preprocessing MASM include %{output}",
    )

    return [DefaultInfo(files = depset([out]))]

h2inc = rule(
    implementation = _h2inc_impl,
    attrs = {
        "src": attr.label(allow_single_file = True, mandatory = True),
        "out": attr.output(mandatory = True),
        "hdrs": attr.label_list(allow_files = True),
        "includes": attr.string_list(),
        "defines": attr.string_list(),
        "deps": attr.label_list(providers = [CcInfo]),
        "_h2inc_tool": attr.label(
            default = Label("//bazel:h2inc_tool"),
            executable = True,
            cfg = "exec",
        ),
    },
)

# ---------------------------------------------------------------------------
# PE module index & CLR debug resource generation (pe_index_tool)
# ---------------------------------------------------------------------------

def _pe_module_index_impl(ctx):
    out = ctx.outputs.out
    ctx.actions.run(
        executable = ctx.executable._tool,
        arguments = ["moduleindex", ctx.file.binary.path, out.path],
        inputs = [ctx.file.binary],
        outputs = [out],
        mnemonic = "PeModuleIndex",
        progress_message = "Generating PE module index %{output}",
    )
    return [DefaultInfo(files = depset([out]))]

pe_module_index = rule(
    implementation = _pe_module_index_impl,
    attrs = {
        "binary": attr.label(allow_single_file = True, mandatory = True),
        "out": attr.output(mandatory = True),
        "_tool": attr.label(
            default = Label("//bazel:pe_index_tool"),
            executable = True,
            cfg = "exec",
        ),
    },
)

def _clr_debug_resource_impl(ctx):
    out = ctx.outputs.out
    ctx.actions.run(
        executable = ctx.executable._tool,
        arguments = ["debugres", ctx.file.dac.path, ctx.file.dbi.path, out.path],
        inputs = [ctx.file.dac, ctx.file.dbi],
        outputs = [out],
        mnemonic = "ClrDebugResource",
        progress_message = "Generating CLR debug resource %{output}",
    )
    return [DefaultInfo(files = depset([out]))]

clr_debug_resource = rule(
    implementation = _clr_debug_resource_impl,
    attrs = {
        "dac": attr.label(allow_single_file = True, mandatory = True),
        "dbi": attr.label(allow_single_file = True, mandatory = True),
        "out": attr.output(mandatory = True),
        "_tool": attr.label(
            default = Label("//bazel:pe_index_tool"),
            executable = True,
            cfg = "exec",
        ),
    },
)

# ---------------------------------------------------------------------------
# Export symbol list generation (eng/native/generateexportedsymbols.sh)
# ---------------------------------------------------------------------------

def generate_exports(name, src, out):
    """Generates a macOS exported symbols list or Linux ELF version script from a .src/.def file."""
    native.genrule(
        name = name,
        srcs = [src] + select({
            "//bazel:linux": ["//eng/native:generateversionscript.sh"],
            "//conditions:default": ["//eng/native:generateexportedsymbols.sh"],
        }),
        outs = [out],
        cmd = select({
            "//bazel:linux": "$(location //eng/native:generateversionscript.sh) $(location " + src + ") '' > $@",
            "//conditions:default": "$(location //eng/native:generateexportedsymbols.sh) $(location " + src + ") > $@",
        }),
    )

# ---------------------------------------------------------------------------
# Native string resource table generation (processrc.sh, Unix-only)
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

def _event_data_gen_impl(ctx):
    flavor = ctx.attr.flavor
    provider = ctx.attr.provider
    stub_eventpipe = ctx.attr.stub_eventpipe
    out_subdir = ctx.attr.out_subdir

    providers = ["dotnetruntime", "dotnetruntimerundown", "dotnetruntimeprivate"]
    if flavor == "coreclr":
        providers.append("dotnetruntimestress")

    def _decl(rel):
        path = (out_subdir + "/" + rel) if out_subdir else rel
        return ctx.actions.declare_file(path)

    eventpipe_srcs = [_decl("eventpipe/eventpipehelpers.cpp")]
    for p in providers:
        eventpipe_srcs.append(_decl("eventpipe/" + p + ".cpp"))

    headers = []
    clretwallmain_cpp = []
    disabledclretwallmain_cpp = []
    etw_rc_files = []
    all_outs = list(eventpipe_srcs)

    if not stub_eventpipe:
        for h in ["etmdummy.h", "clretwallmain.h", "clreventpipewriteevents.h"]:
            f = _decl(h)
            headers.append(f)
            all_outs.append(f)
        if flavor == "nativeaot":
            f1 = _decl("clretwallmain.cpp")
            f2 = _decl("disabledclretwallmain.cpp")
            clretwallmain_cpp.append(f1)
            disabledclretwallmain_cpp.append(f2)
            all_outs.extend([f1, f2])
        elif provider != "etw":
            f = _decl("clrproviders.h")
            headers.append(f)
            all_outs.append(f)
        if flavor == "coreclr" or provider == "etw":
            f = _decl("clrxplatevents.h")
            headers.append(f)
            all_outs.append(f)
        if provider == "etw":
            for h in ["etw/ClrEtwAll.h", "etw/etwmacros.h"]:
                f = _decl(h)
                headers.append(f)
                all_outs.append(f)
            for r in ["etw/ClrEtwAll.rc", "etw/ClrEtwAll_MSG00001.bin", "etw/ClrEtwAllTEMP.bin"]:
                f = _decl(r)
                etw_rc_files.append(f)
                all_outs.append(f)

    out_root = ctx.bin_dir.path + "/" + ctx.label.package
    if out_subdir:
        out_root = out_root + "/" + out_subdir

    inputs = [ctx.file._script, ctx.file.manifest, ctx.file.exclusions]
    extra_args = []
    if ctx.file.inclusion_list:
        inputs.append(ctx.file.inclusion_list)
        extra_args.extend(["--inclusion-list", ctx.file.inclusion_list.path])
    if stub_eventpipe:
        extra_args.append("--stub-eventpipe")

    if provider == "etw":
        # Windows native execution using cmd.exe (no bash needed)
        win_sdk_bin_bs = WIN_SDK_BIN.replace("/", "\\")
        bat = ctx.actions.declare_file(ctx.label.name + "_run.bat")
        extra_str = " ".join(extra_args)
        ws_root_bs = WORKSPACE_ROOT.replace("/", "\\")
        dotnet_bs = DOTNET_EXE.replace("/", "\\")
        script_real = ws_root_bs + "\\src\\coreclr\\scripts\\EventDataGenerator.cs"
        bat_content = """@echo off
setlocal
set Platform=
set "PROGRAMDATA=C:\\ProgramData"
set "USERPROFILE={userprofile}"
set "APPDATA={appdata}"
set "LOCALAPPDATA={localappdata}"
set "PATH={win_sdk_bin};%PATH%"
set "DOTNET_CLI_HOME=%TEMP%\\dotnet_bazel_home"
set DOTNET_NOLOGO=1
set DOTNET_SKIP_FIRST_TIME_EXPERIENCE=1
set "DOTNET={ws_root}\\.dotnet\\dotnet.exe"
if not exist "%DOTNET%" set "DOTNET={dotnet_fallback}"
if not exist "{out_root}" mkdir "{out_root}"
"%DOTNET%" run --file "{script}" -c Release -- --flavor {flavor} --provider {provider} --manifest "{manifest}" --exclusion-list "{exclusions}" --output "{out_root}" {extra}
exit /b %ERRORLEVEL%
""".format(
            userprofile = USERPROFILE.replace("/", "\\"),
            appdata = APPDATA.replace("/", "\\"),
            localappdata = LOCALAPPDATA.replace("/", "\\"),
            win_sdk_bin = win_sdk_bin_bs,
            ws_root = ws_root_bs,
            dotnet_fallback = dotnet_bs,
            script = script_real,
            out_root = out_root.replace("/", "\\"),
            flavor = flavor,
            provider = provider,
            manifest = ctx.file.manifest.path.replace("/", "\\"),
            exclusions = ctx.file.exclusions.path.replace("/", "\\"),
            extra = extra_str.replace("/", "\\"),
        )
        ctx.actions.write(output = bat, content = bat_content)
        ctx.actions.run(
            executable = "cmd.exe",
            arguments = ["/c", bat.path.replace("/", "\\")],
            inputs = inputs + [bat],
            outputs = all_outs,
            execution_requirements = {"local": "1"},
            use_default_shell_env = True,
            mnemonic = "EventDataGen",
            progress_message = "Generating " + flavor + " eventing sources (" + provider + ")",
        )
    else:
        extra_str = " ".join(extra_args)
        cmd = (
            'REPO_ROOT="$(dirname "$(dirname "$(dirname "$(dirname "$(realpath "{script}")")")")")" && ' +
            'mkdir -p "{out_root}" /tmp/dotnet_bazel_home && ' +
            'if [ -x "$REPO_ROOT/.dotnet/dotnet" ]; then ' +
            '  USER_HOME="${{HOME:-$(getent passwd "$(id -u)" 2>/dev/null | cut -d: -f6)}}"; ' +
            '  NUGET_DIR="${{NUGET_PACKAGES:-$USER_HOME/.nuget/packages}}"; ' +
            '  HOME=/tmp/dotnet_bazel_home NUGET_PACKAGES="$NUGET_DIR" DOTNET_CLI_HOME=/tmp/dotnet_bazel_home DOTNET_NOLOGO=1 DOTNET_SKIP_FIRST_TIME_EXPERIENCE=1 ' +
            '  "$REPO_ROOT/.dotnet/dotnet" run --file "{script}" -c Release -p:NuGetAudit=false -- ' +
            '  --flavor {flavor} --provider {provider} ' +
            '  --manifest "{manifest}" --exclusion-list "{exclusions}" ' +
            '  --output "{out_root}" {extra}; ' +
            'else ' +
            '  DOTNET="$(which dotnet)"; ' +
            '  MAJOR="$(cd /tmp && "$DOTNET" --version 2>/dev/null | cut -d. -f1)"; ' +
            '  [ -n "$MAJOR" ] || MAJOR="10"; ' +
            '  USER_HOME="${{HOME:-$(getent passwd "$(id -u)" 2>/dev/null | cut -d: -f6)}}"; ' +
            '  NUGET_DIR="${{NUGET_PACKAGES:-$USER_HOME/.nuget/packages}}"; ' +
            '  SCL_DLL="$(ls -1 "$NUGET_DIR"/system.commandline/*/lib/net"$MAJOR".0/System.CommandLine.dll "$NUGET_DIR"/system.commandline/*/lib/net*/System.CommandLine.dll 2>/dev/null | tail -n 1)"; ' +
            '  if [ -n "$SCL_DLL" ]; then ' +
            '    TMPPROJ="$(mktemp -d /tmp/dotnet_bazel_evgen.XXXXXX)"; ' +
            '    trap "rm -rf \\"$TMPPROJ\\"" EXIT; ' +
            '    sed "/^#:/d" "{script}" > "$TMPPROJ/EventDataGenerator.cs"; ' +
            '    printf "<Project Sdk=\\"Microsoft.NET.Sdk\\"><PropertyGroup><OutputType>Exe</OutputType><TargetFramework>net%s.0</TargetFramework><ImplicitUsings>enable</ImplicitUsings><Nullable>enable</Nullable><ImportDirectoryBuildProps>false</ImportDirectoryBuildProps><ImportDirectoryBuildTargets>false</ImportDirectoryBuildTargets></PropertyGroup><ItemGroup><Reference Include=\\"%s\\" /></ItemGroup></Project>\\n" "$MAJOR" "$SCL_DLL" > "$TMPPROJ/evgen.csproj"; ' +
            '    ABS_MANIFEST="$(realpath "{manifest}")"; ' +
            '    ABS_EXCLUSIONS="$(realpath "{exclusions}")"; ' +
            '    ABS_OUT="$(realpath "{out_root}")"; ' +
            '    EXTRA_ARGS=""; ' +
            ('    EXTRA_ARGS="$EXTRA_ARGS --inclusion-list $(realpath "' + ctx.file.inclusion_list.path + '")"; ' if ctx.file.inclusion_list else '') +
            ('    EXTRA_ARGS="$EXTRA_ARGS --stub-eventpipe"; ' if stub_eventpipe else '') +
            '    (cd "$TMPPROJ" && HOME=/tmp/dotnet_bazel_home DOTNET_CLI_HOME=/tmp/dotnet_bazel_home DOTNET_NOLOGO=1 DOTNET_SKIP_FIRST_TIME_EXPERIENCE=1 ' +
            '     "$DOTNET" run -c Release -- --flavor {flavor} --provider {provider} ' +
            '     --manifest "$ABS_MANIFEST" --exclusion-list "$ABS_EXCLUSIONS" ' +
            '     --output "$ABS_OUT" $EXTRA_ARGS); ' +
            '  else ' +
            '    DOTNET_CLI_HOME=/tmp/dotnet_bazel_home DOTNET_NOLOGO=1 DOTNET_SKIP_FIRST_TIME_EXPERIENCE=1 ' +
            '    "$DOTNET" run --file "{script}" -c Release -- ' +
            '    --flavor {flavor} --provider {provider} ' +
            '    --manifest "{manifest}" --exclusion-list "{exclusions}" ' +
            '    --output "{out_root}" {extra}; ' +
            '  fi; ' +
            'fi'
        ).format(
            script = ctx.file._script.path,
            out_root = out_root,
            flavor = flavor,
            provider = provider,
            manifest = ctx.file.manifest.path,
            exclusions = ctx.file.exclusions.path,
            extra = extra_str,
        )
        ctx.actions.run_shell(
            command = cmd,
            inputs = inputs,
            outputs = all_outs,
            execution_requirements = {"local": "1"},
            use_default_shell_env = True,
            mnemonic = "EventDataGen",
            progress_message = "Generating " + flavor + " eventing sources (" + provider + ")",
        )

    inc_dirs = [out_root]
    if provider == "etw":
        inc_dirs.append(out_root + "/etw")

    comp_ctx = cc_common.create_compilation_context(
        headers = depset(headers),
        includes = depset(inc_dirs),
    )

    return [
        DefaultInfo(files = depset(all_outs)),
        CcInfo(compilation_context = comp_ctx),
        OutputGroupInfo(
            headers = depset(headers),
            eventpipe_srcs = depset(eventpipe_srcs),
            clretwallmain_cpp = depset(clretwallmain_cpp),
            disabledclretwallmain_cpp = depset(disabledclretwallmain_cpp),
            etw_rc_files = depset(etw_rc_files),
        ),
    ]

event_data_gen = rule(
    implementation = _event_data_gen_impl,
    attrs = {
        "flavor": attr.string(mandatory = True, values = ["coreclr", "nativeaot"]),
        "provider": attr.string(mandatory = True, values = ["etw", "lttng", "none"]),
        "manifest": attr.label(allow_single_file = True, mandatory = True),
        "exclusions": attr.label(allow_single_file = True, mandatory = True),
        "inclusion_list": attr.label(allow_single_file = True),
        "stub_eventpipe": attr.bool(default = False),
        "out_subdir": attr.string(default = ""),
        "_script": attr.label(
            default = Label("//src/coreclr/scripts:EventDataGenerator.cs"),
            allow_single_file = True,
        ),
    },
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
