"""Repository rule to discover Windows SDK (rc.exe, mc.exe) and MSVC (ml64.exe, cl.exe) paths."""

def _find_latest_subdir(path_obj, prefix = ""):
    if not path_obj.exists:
        return None
    entries = []
    for child in path_obj.readdir():
        name = child.basename
        if prefix and not name.startswith(prefix):
            continue
        entries.append((name, child))
    if not entries:
        return None
    entries.sort(key = lambda x: x[0])
    return entries[-1][1]

def _find_msvc_dir(repository_ctx):
    vc_candidates = []
    env_vc = repository_ctx.os.environ.get("BAZEL_VC", "")
    if env_vc:
        vc_candidates.append(repository_ctx.path(env_vc))

    for pf in ["C:/Program Files/Microsoft Visual Studio", "C:/Program Files (x86)/Microsoft Visual Studio"]:
        vs_root = repository_ctx.path(pf)
        if not vs_root.exists:
            continue
        years = sorted(vs_root.readdir(), key = lambda p: p.basename, reverse = True)
        for year_dir in years:
            if not year_dir.exists:
                continue
            for edition_dir in year_dir.readdir():
                vc = edition_dir.get_child("VC")
                if vc.exists:
                    vc_candidates.append(vc)

    for vc in vc_candidates:
        msvc_root = vc.get_child("Tools").get_child("MSVC")
        if not msvc_root.exists:
            continue
        versions = sorted(msvc_root.readdir(), key = lambda p: p.basename, reverse = True)
        for ver in versions:
            bin_dir = ver.get_child("bin").get_child("Hostx64").get_child("x64")
            if bin_dir.get_child("ml64.exe").exists and bin_dir.get_child("cl.exe").exists:
                return str(bin_dir).replace("\\", "/"), str(ver.get_child("include")).replace("\\", "/")

    return "", ""

def _find_win_sdk(repository_ctx):
    sdk_root = repository_ctx.path(repository_ctx.os.environ.get("WINDOWSSDKDIR", "C:/Program Files (x86)/Windows Kits/10"))
    bin_root = sdk_root.get_child("bin")
    if not bin_root.exists:
        return "", []
    versions = sorted([c for c in bin_root.readdir() if c.basename.startswith("10.")], key = lambda p: p.basename, reverse = True)
    for ver in versions:
        x64_bin = ver.get_child("x64")
        if x64_bin.get_child("rc.exe").exists and x64_bin.get_child("mc.exe").exists:
            inc_ver = sdk_root.get_child("Include").get_child(ver.basename)
            includes = []
            for sub in ["um", "shared", "ucrt", "winrt"]:
                d = inc_ver.get_child(sub)
                if d.exists:
                    includes.append(str(d).replace("\\", "/"))
            return str(x64_bin).replace("\\", "/"), includes
    return "", []

def _local_win_sdk_impl(repository_ctx):
    is_windows = repository_ctx.os.name.lower().startswith("windows")
    if not is_windows:
        repository_ctx.file("defs.bzl", """
WIN_SDK_BIN = ""
WIN_SDK_INCLUDES = []
MSVC_BIN = ""
MSVC_INCLUDE = ""
WORKSPACE_ROOT = ""
DOTNET_EXE = ""
USERPROFILE = ""
APPDATA = ""
LOCALAPPDATA = ""
""")
        repository_ctx.file("BUILD.bazel", """
package(default_visibility = ["//visibility:public"])
""")
        return

    msvc_bin, msvc_include = _find_msvc_dir(repository_ctx)
    win_sdk_bin, win_sdk_includes = _find_win_sdk(repository_ctx)
    workspace_root = str(repository_ctx.workspace_root).replace("\\", "/")
    dotnet_local = repository_ctx.workspace_root.get_child(".dotnet").get_child("dotnet.exe")
    dotnet_exe = str(dotnet_local).replace("\\", "/") if dotnet_local.exists else "C:/Program Files/dotnet/dotnet.exe"
    userprofile = repository_ctx.os.environ.get("USERPROFILE", "").replace("\\", "/")
    appdata = repository_ctx.os.environ.get("APPDATA", "").replace("\\", "/")
    localappdata = repository_ctx.os.environ.get("LOCALAPPDATA", "").replace("\\", "/")

    repository_ctx.file("defs.bzl", """
WIN_SDK_BIN = {win_sdk_bin}
WIN_SDK_INCLUDES = {win_sdk_includes}
MSVC_BIN = {msvc_bin}
MSVC_INCLUDE = {msvc_include}
WORKSPACE_ROOT = {workspace_root}
DOTNET_EXE = {dotnet_exe}
USERPROFILE = {userprofile}
APPDATA = {appdata}
LOCALAPPDATA = {localappdata}
""".format(
        win_sdk_bin = repr(win_sdk_bin),
        win_sdk_includes = repr(win_sdk_includes),
        msvc_bin = repr(msvc_bin),
        msvc_include = repr(msvc_include),
        workspace_root = repr(workspace_root),
        dotnet_exe = repr(dotnet_exe),
        userprofile = repr(userprofile),
        appdata = repr(appdata),
        localappdata = repr(localappdata),
    ))
    repository_ctx.file("BUILD.bazel", """
package(default_visibility = ["//visibility:public"])
""")

local_win_sdk = repository_rule(
    implementation = _local_win_sdk_impl,
    local = True,
    environ = ["BAZEL_VC", "WINDOWSSDKDIR", "USERPROFILE", "APPDATA", "LOCALAPPDATA"],
)

def _win_sdk_ext_impl(module_ctx):
    local_win_sdk(name = "local_win_sdk")

win_sdk_ext = module_extension(
    implementation = _win_sdk_ext_impl,
)
