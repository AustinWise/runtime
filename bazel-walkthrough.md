# Bazel Build System for CoreCLR Native (`Clr.Native`) — Walkthrough

## Summary

Converted the full native `Clr.Native` build (equivalent to `./build.sh -subset Clr.Native` / `src/coreclr/build-runtime.sh`) and its `src/native` and `src/native/external` dependencies to **Bazel 9 (`rules_cc`)** with **zero dependency on CMake**.

All 41 top-level native artifacts can now be built with a single command:

```bash
bazel build //src/coreclr:clr_native
```

Individual component groups matching `src/coreclr/components.cmake` are also available:

- `bazel build //src/coreclr:runtime` (`libcoreclr.dylib`, `libclrjit.dylib`, `corerun`, `libclrgc.dylib`, `libclrgcexp.dylib`, `libclrinterpreter.dylib`, `singlefilehost`, `createdump`, `ildasm`, `libmscordaccore.dylib`, `libmscordbi*.dylib`, `libruntimeinfo.a`, `libcoreclrpal.a`, `System.*.Native.a`)
- `bazel build //src/coreclr:jit` / `//src/coreclr:alljits` (host JIT + all 6 cross-target JITs)
- `bazel build //src/coreclr:hosts` (`corerun`, `singlefilehost`, `watchdog`)
- `bazel build //src/coreclr:debug` (`libmscordaccore.dylib`, `libmscordbi.dylib`, `libmscordbi_universal.dylib`, `libruntimeinfo.a`, `createdump`)
- `bazel build //src/coreclr:iltools` (`ildasm`)
- `bazel build //src/coreclr:spmi` (`libsuperpmi-jitinterface.a`, `libsuperpmi-shim-jitinterface.a`)
- `bazel build //src/coreclr:nativeaot` (`libRuntime.WorkstationGC.a`, `libRuntime.ServerGC.a`, `libstandalonegc-*.a`, `libRuntime.Vxsort*.a`, `libeventpipe-*.a`, `libbootstrapperdll.a`, `libjitinterface_arm64.dylib`, `libaotminipal.a`)

Build configurations (`Debug`, `Checked`, `Release`) are selectable via `.bazelrc` presets:

```bash
bazel build --config=debug //src/coreclr:clr_native
bazel build --config=checked //src/coreclr:clr_native
bazel build --config=release //src/coreclr:clr_native
```

---

## Key Changes Made

### Phase 0: Shared Bazel Infrastructure
- [MODULE.bazel](file:///Users/kame/src/dotnet/runtime/MODULE.bazel): Added `bazel_skylib` (`1.9.0`), `platforms` (`1.0.0`), and the `icu_ext` local repository extension (`@local_icu//:icu_headers`) for `System.Globalization.Native`.
- [.bazelrc](file:///Users/kame/src/dotnet/runtime/.bazelrc) & [.bazelignore](file:///Users/kame/src/dotnet/runtime/.bazelignore): Added `debug`/`checked`/`release` configs, macOS `14.0` deployment target defaults, and enabled `src/native/external/` while ignoring `artifacts` and `.dotnet`.
- [bazel/configure_header.bzl](file:///Users/kame/src/dotnet/runtime/bazel/configure_header.bzl) & [bazel/configure_header.py](file:///Users/kame/src/dotnet/runtime/bazel/configure_header.py): Pure-Bazel replacement for CMake's `configure_file()` (`#cmakedefine01`, `#cmakedefine`, `@VAR@`, `${VAR}`) driven by `select()` platform dictionaries.
- [bazel/clr_rules.bzl](file:///Users/kame/src/dotnet/runtime/bazel/clr_rules.bzl) & [bazel/BUILD.bazel](file:///Users/kame/src/dotnet/runtime/bazel/BUILD.bazel): Shared compiler flags, CoreCLR feature defines, `version_files`, `generate_exports`, `native_resources` (`clang -E -P` + `processrc.sh`), `event_data_gen` (invoking `EventDataGenerator.cs` via `.dotnet/dotnet`), and `cdac_descriptor`.

### Milestones 1–5: Native Packages Converted
- **Foundations (`src/native/*`, `src/coreclr/minipal`, `src/coreclr/nativeresources`)**: Replaced the CMake genrule in [src/native/minipal/BUILD](file:///Users/kame/src/dotnet/runtime/src/native/minipal/BUILD) with `configure_header` (outputting into `generated/minipalconfig.h` so `minipal/time.h` does not shadow system `<time.h>`), and added `BUILD.bazel` files for `containers`, `eventpipe`, `watchdog`, `coreclr/minipal`, `coreclr/runtime`, and `nativeresources`.
- **PAL & Globalization**: Added [src/coreclr/pal/src/BUILD.bazel](file:///Users/kame/src/dotnet/runtime/src/coreclr/pal/src/BUILD.bazel) (27 C++/ARM64 `.S` files + `config.h`) and [src/native/libs/System.Globalization.Native/BUILD.bazel](file:///Users/kame/src/dotnet/runtime/src/native/libs/System.Globalization.Native/BUILD.bazel) (C + Objective-C `.m` + `@local_icu`).
- **Core Runtime, JIT & Host**: Added `BUILD.bazel` files across `inc` (`corguids` + `EventDataGenerator.cs`), `dlls/mscorrc`, `utilcode`, `md/{compiler,enc,runtime}`, `gc`, `gcinfo`, `unwinder`, `interop`, `binder`, `debug/{debug-pal,crashreport,ee}`, `vm` (including unity-built EventPipe/DiagnosticServer and cDAC descriptors), `dlls/mscoree/coreclr` (`libcoreclr.dylib` & `coreclr_static`), `jit` (`libclrjit.dylib`), and `hosts/corerun` (`corerun`).
- **Standalone GC, Interpreter, Debuggers & Tools**: Added `libclrgc.dylib`, `libclrgcexp.dylib`, `libclrinterpreter.dylib`, `libjitinterface_arm64.dylib`, `createdump` (with `src/native/external/libunwind`), `ildasm`, `libmscordaccore.dylib`, `libmscordbi.dylib`, `libmscordbi_universal.dylib`, `libruntimeinfo.a` (with `genmoduleindex.sh`), `superpmi-jitinterface`, and all 6 cross-target JIT libraries (`src/coreclr/jit/jit_targets.bzl`).
- **External Libs, `libs-native`, `singlefilehost` & NativeAOT**: Added in-tree Bazel targets for `zlib-ng`, `zstd`, `rapidjson`, `llvm-libunwind`, updated `brotli/BUILD.bazel` for Bazel 9 `load()` rules, added all `src/native/libs/*` static libraries (including `pal_swiftbindings.swift` via `xcrun swiftc` and non-ARC Objective-C `.m` files), `//src/native/corehost:singlefilehost`, `//src/coreclr/nativeaot/Runtime:*` (including `AsmOffsets.inc`), and the top-level [src/coreclr/BUILD.bazel](file:///Users/kame/src/dotnet/runtime/src/coreclr/BUILD.bazel).

---

## Validation Results

Validated against the reference CMake build in `artifacts/bin/coreclr/osx.arm64.Debug/` and `artifacts/obj/coreclr/osx.arm64.Debug/`:

### 1. Full Build
- `bazel build //src/coreclr:clr_native` succeeded with exit code `0`, producing all 41 top-level artifacts.

### 2. Zero-CMake Verification
- Confirmed no `BUILD`, `BUILD.bazel`, or `.bzl` rule invokes `cmake`, `ninja`, or `make`.

### 3. Exported Symbol Parity (`nm -gU` vs CMake)

| Artifact | Result | Exported Symbols |
| :--- | :---: | :--- |
| `corerun` | PASS | 1 (100% identical) |
| `libcoreclr.dylib` | PASS | 11 (100% identical) |
| `libclrjit.dylib` | PASS | 5 (100% identical) |
| `libclrjit_universal_arm64_arm64.dylib` | PASS | 5 (100% identical) |
| `libclrjit_universal_arm_arm64.dylib` | PASS | 5 (100% identical) |
| `libclrjit_universal_wasm_arm64.dylib` | PASS | 5 (100% identical) |
| `libclrjit_unix_x64_arm64.dylib` | PASS | 5 (100% identical) |
| `libclrjit_win_x64_arm64.dylib` | PASS | 5 (100% identical) |
| `libclrjit_win_x86_arm64.dylib` | PASS | 5 (100% identical) |
| `libclrinterpreter.dylib` | PASS | 2 (100% identical) |
| `libmscordaccore.dylib` | PASS | 43 (100% identical) |
| `libmscordbi.dylib` | PASS | 9 (100% identical) |
| `libmscordbi_universal.dylib` | PASS | 2 (100% identical) |
| `libjitinterface_arm64.dylib` | PASS | 8 (100% identical) |

### 4. Generated Config Header Parity (`diff -u` vs CMake)
All 12 generated config/offset headers matched CMake's outputs **byte-for-byte**:
- `shared_minipal/minipalconfig.h`
- `containers/dn-config.h`
- `inc/ep-shared-config.h`
- `pal/src/config.h`
- `libs-native/Common/pal_config.h`
- `libs-native/System.Globalization.Native/config.h`
- `hosts/corerun/config.h`
- `gc/unix/config.gc.h`
- `debug/crashreport/config.h`
- `debug/createdump/config.h`
- `nativeaot/Runtime/config.h`
- `nativeaot/Runtime/AsmOffsets.inc`

### 5. Binary Smoke Check
- Executed `./bazel-bin/src/coreclr/hosts/corerun/corerun --help` — ran cleanly and printed the expected usage output.
