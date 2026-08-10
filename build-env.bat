@echo off

set PATH=%PATH%;D:\softwares\protoc-35.1-win32\bin
set VC_LTL=D:\softwares\protoc-35.1-win32\thunk\VC-LTL-Binary
set YY_THUNKS=D:\softwares\protoc-35.1-win32\thunk\YY-Thunks-Objs

:: 1. redirect all caches to D drive (only effective in current cmd window, does not pollute system env vars)
set "JAVA_HOME=D:\softwares\java\java-sdk-17"
set "GRADLE_USER_HOME=D:\softwares\gradle\.gradle"
set "ANDROID_HOME=D:\softwares\android\sdk"
set "ANDROID_AVD_HOME=D:\softwares\android\.android\avd"
set "NDK_HOME=D:\softwares\android\sdk\ndk\27.0.12077973"

:: 2. Android NDK cross-compilation config
set "LIBCLANG_PATH=C:\Program Files\LLVM\bin"
set "NDK_BIN=D:\softwares\android\sdk\ndk\27.0.12077973\toolchains\llvm\prebuilt\windows-x86_64\bin"
set "CC_aarch64-linux-android=%NDK_BIN%\aarch64-linux-android24-clang.cmd"
set "CARGO_TARGET_AARCH64_LINUX_ANDROID_LINKER=%NDK_BIN%\aarch64-linux-android24-clang.cmd"
set "AR_aarch64-linux-android=%NDK_BIN%\llvm-ar.exe"

:: bindgen env vars - use forward slashes to avoid clang/Windows path issues
set "BINDGEN_EXTRA_CLANG_ARGS=--sysroot=D:/softwares/android/sdk/ndk/27.0.12077973/toolchains/llvm/prebuilt/windows-x86_64/sysroot"
set "BINDGEN_EXTRA_CLANG_ARGS_aarch64-linux-android=--sysroot=D:/softwares/android/sdk/ndk/27.0.12077973/toolchains/llvm/prebuilt/windows-x86_64/sysroot"
set "BINDGEN_EXTRA_CLANG_ARGS_aarch64_linux_android=--sysroot=D:/softwares/android/sdk/ndk/27.0.12077973/toolchains/llvm/prebuilt/windows-x86_64/sysroot"

:: 3. temporarily add D drive build toolchain to PATH
set "PATH=%PATH%;D:\softwares\android\sdk\cmdline-tools\latest\bin;D:\softwares\android\sdk\platform-tools"

echo rustup target add aarch64-linux-android
echo rustup target add x86_64-unknown-linux-musl
