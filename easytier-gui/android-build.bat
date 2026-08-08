@echo off
setlocal

echo ============================================
echo   EasyTier Android Build
echo ============================================
echo.

cd /d "%~dp0"

:: 1. load env
echo [1/4] Loading environment...
call env.bat
if %errorlevel% neq 0 exit /b 1

:: 2. cargo build (generate .so)
echo [2/4] Building Rust library...
cd /d "%~dp0"
cargo build --package easytier-gui --manifest-path src-tauri\Cargo.toml --target aarch64-linux-android --features tauri/custom-protocol --lib --release
if %errorlevel% neq 0 (
    echo ERROR: cargo build failed.
    exit /b 1
)

:: 3. copy .so to jniLibs (replace symlink)
echo [3/4] Copying .so to jniLibs...
set "SO_SRC=..\target\aarch64-linux-android\release\libapp_lib.so"
set "JNI_DIR=src-tauri\gen\android\app\src\main\jniLibs\arm64-v8a"
if not exist "%JNI_DIR%" mkdir "%JNI_DIR%"
copy /Y "%SO_SRC%" "%JNI_DIR%\libapp_lib.so" >nul
if %errorlevel% neq 0 (
    echo ERROR: Failed to copy .so
    exit /b 1
)
echo Done.

:: 4. use gradle to package directly (skip rustBuild tasks, .so already compiled and copied manually)
echo [4/4] Building APK...
cd /d "%~dp0src-tauri\gen\android"
call gradlew.bat assembleArm64Release -x rustBuildUniversalRelease -x rustBuildArm64Release -x rustBuildArmRelease -x rustBuildX86Release -x rustBuildX86_64Release
if %errorlevel% neq 0 (
    echo ERROR: Gradle build failed.
    exit /b 1
)

cd /d "%~dp0"

echo.
echo ============================================
echo   APK built successfully!
echo   arm64: app\build\outputs\apk\arm64\release\app-arm64-release.apk
echo ============================================
