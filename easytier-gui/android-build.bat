@echo off
setlocal

echo ============================================
echo   EasyTier Android Build
echo ============================================
echo.

cd /d "%~dp0"

::: 1. load env
echo [1/6] Loading environment...
call ..\build-env.bat
if %errorlevel% neq 0 exit /b 1

::: 2. build frontend-lib first (easytier-gui consumes its dist)
echo [2/6] Building frontend-lib...
cd /d "%~dp0\..\easytier-web\frontend-lib"
call pnpm build
if %errorlevel% neq 0 (
    echo ERROR: frontend-lib build failed.
    exit /b 1
)

::: 3. build frontend (must run before gradle, replaces rustBuild* task behavior)
echo [3/6] Building frontend...
cd /d "%~dp0"
call pnpm build
if %errorlevel% neq 0 (
    echo ERROR: Frontend build failed.
    exit /b 1
)

::: 4. cargo build (generate .so)
echo [4/6] Building Rust library...
cd /d "%~dp0"
cargo build --package easytier-gui --manifest-path src-tauri\Cargo.toml --target aarch64-linux-android --features tauri/custom-protocol --lib --release
if %errorlevel% neq 0 (
    echo ERROR: cargo build failed.
    exit /b 1
)

::: 5. copy .so to jniLibs (replace symlink)
echo [5/6] Copying .so to jniLibs...
set "SO_SRC=..\target\aarch64-linux-android\release\libapp_lib.so"
set "JNI_DIR=src-tauri\gen\android\app\src\main\jniLibs\arm64-v8a"
if not exist "%JNI_DIR%" mkdir "%JNI_DIR%"
copy /Y "%SO_SRC%" "%JNI_DIR%\libapp_lib.so" >nul
if %errorlevel% neq 0 (
    echo ERROR: Failed to copy .so
    exit /b 1
)
echo Done.

::: 6. use gradle to package directly (skip rustBuild tasks, frontend and .so already built/copied manually)
echo [6/6] Building APK...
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
