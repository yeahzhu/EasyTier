
set PATH=%PATH%;D:\softwares\protoc-35.1-win32\bin
set VC_LTL=D:\softwares\protoc-35.1-win32\thunk\VC-LTL-Binary
set YY_THUNKS=D:\softwares\protoc-35.1-win32\thunk\YY-Thunks-Objs

:: 1. 强行重定向所有缓存到 D 盘（仅在当前命令行窗口生效，不污染系统环境变量）
set "JAVA_HOME=D:\softwares\java\java-sdk-17"
set "GRADLE_USER_HOME=D:\softwares\gradle\.gradle"
set "ANDROID_HOME=D:\softwares\android\sdk"
set "ANDROID_AVD_HOME=D:\softwares\android\.android\avd"
set "NDK_HOME=D:\softwares\android\sdk\ndk\27.0.12077973"

:: 2. Android NDK 交叉编译配置
set "LIBCLANG_PATH=C:\Program Files\LLVM\bin"
set "CC_aarch64-linux-android=D:\softwares\android\sdk\ndk\27.0.12077973\toolchains\llvm\prebuilt\windows-x86_64\bin\aarch64-linux-android24-clang.cmd"

:: bindgen env vars - 使用正斜杠避免 clang/Windows 路径解析问题
set "BINDGEN_EXTRA_CLANG_ARGS=--sysroot=D:/softwares/android/sdk/ndk/27.0.12077973/toolchains/llvm/prebuilt/windows-x86_64/sysroot"
set "BINDGEN_EXTRA_CLANG_ARGS_aarch64-linux-android=--sysroot=D:/softwares/android/sdk/ndk/27.0.12077973/toolchains/llvm/prebuilt/windows-x86_64/sysroot"
set "BINDGEN_EXTRA_CLANG_ARGS_aarch64_linux_android=--sysroot=D:/softwares/android/sdk/ndk/27.0.12077973/toolchains/llvm/prebuilt/windows-x86_64/sysroot"

:: 3. 临时将 D 盘的编译工具箱加入当前 PATH
set "PATH=%PATH%;D:\softwares\android\sdk\cmdline-tools\latest\bin;D:\softwares\android\sdk\platform-tools"

echo rustup target add aarch64-linux-android
