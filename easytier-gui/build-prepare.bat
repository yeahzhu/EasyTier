@echo off
setlocal enabledelayedexpansion

echo ============================================
echo   EasyTier GUI Build Script
echo ============================================
echo.

REM Get script directory and project root
set "SCRIPT_DIR=%~dp0"
set "PROJECT_ROOT=%SCRIPT_DIR%.."

REM Step 1: Check Node.js
echo [1/8] Checking Node.js...
where node >nul 2>&1
if %errorlevel% neq 0 (
    echo ERROR: Node.js is not installed. Please install Node.js from https://nodejs.org/
    exit /b 1
)
echo Node.js found.

REM Step 2: Check pnpm
echo [2/8] Checking pnpm...
where pnpm >nul 2>&1
if %errorlevel% neq 0 (
    echo pnpm not found, installing...
    npm install -g pnpm
    if %errorlevel% neq 0 (
        echo ERROR: Failed to install pnpm.
        exit /b 1
    )
)
echo pnpm found.

REM Step 3: Check Rust
echo [3/8] Checking Rust...
where rustc >nul 2>&1
if %errorlevel% neq 0 (
    echo ERROR: Rust is not installed. Please install Rust from https://rustup.rs/
    exit /b 1
)
echo Rust found:
rustc --version

REM Step 4: Check protoc (Protobuf compiler)
echo [4/8] Checking protoc...
where protoc >nul 2>&1
if %errorlevel% neq 0 (
    echo ERROR: protoc is not installed.
    echo Please download protoc from: https://github.com/protocolbuffers/protobuf/releases
    echo 1. Download protoc-*-win64.zip
    echo 2. Extract to a folder ^(e.g. C:\protoc^)
    echo 3. Add C:\protoc\bin to your system PATH
    exit /b 1
)
echo protoc found:
protoc --version

REM Step 5: Check thunk dependencies (VC-LTL and YY-Thunks for old Windows support)
echo [5/8] Checking thunk dependencies...
set "VC_LTL_OK=1"
set "YY_THUNKS_OK=1"

if "%VC_LTL%"=="" (
    set "VC_LTL_OK=0"
) else (
    if not exist "%VC_LTL%" (
        set "VC_LTL_OK=0"
    )
)

if "%YY_THUNKS%"=="" (
    set "YY_THUNKS_OK=0"
) else (
    if not exist "%YY_THUNKS%" (
        set "YY_THUNKS_OK=0"
    )
)

if "%VC_LTL_OK%"=="0" (
    echo WARNING: VC_LTL environment variable not set or path not found.
    echo   This build requires VC-LTL5 library for old Windows compatibility.
    echo.
    echo   To fix, please do the following:
    echo   1. Download VC-LTL-Binary.7z from:
    echo      https://github.com/Chuyu-Team/VC-LTL5/releases/download/v5.2.2/VC-LTL-Binary.7z
    echo   2. Download YY-Thunks-Objs.zip from:
    echo      https://github.com/Chuyu-Team/YY-Thunks/releases/download/v1.1.7/YY-Thunks-Objs.zip
    echo   3. Extract VC-LTL-Binary.7z to C:\thunk\VC-LTL-5.2.2
    echo      ^(requires 7-Zip installed^)
    echo   4. Extract YY-Thunks-Objs.zip to C:\thunk\YY-Thunks-1.1.7
    echo   5. Set environment variables:
    echo        VC_LTL=C:\thunk\VC-LTL-5.2.2
    echo        YY_THUNKS=C:\thunk\YY-Thunks-1.1.7
    echo      ^(Win+R -^> sysdm.cpl -^> Advanced -^> Environment Variables^)
    echo.
    echo   OR set proxy if you have one:
    echo        set HTTP_PROXY=http://127.0.0.1:9898
    echo        set HTTPS_PROXY=http://127.0.0.1:9898
    echo   Then let the build download automatically.
    echo.
    exit /b 1
)

echo VC_LTL: %VC_LTL%
echo YY_THUNKS: %YY_THUNKS%

REM Step 6: Copy runtime DLLs/SYS to src-tauri
echo [6/8] Preparing runtime DLLs...
set "SRC_TAURI=%PROJECT_ROOT%\easytier-gui\src-tauri"
set "THIRD_PARTY=%PROJECT_ROOT%\easytier\third_party\x86_64"

REM Copy WinDivert64.sys and Packet.dll from third_party (if present)
set "MISSING_DLL=0"

if exist "%THIRD_PARTY%\*.sys" (
    copy /Y "%THIRD_PARTY%\*.sys" "%SRC_TAURI%\" >nul
    echo Copied WinDivert64.sys to src-tauri.
) else (
    echo WARNING: WinDivert64.sys not found in third_party.
)

if exist "%THIRD_PARTY%\Packet.dll" (
    copy /Y "%THIRD_PARTY%\Packet.dll" "%SRC_TAURI%\" >nul
    echo Copied Packet.dll ^(from third_party^) to src-tauri.
)

REM Check for wintun.dll
if not exist "%SRC_TAURI%\wintun.dll" (
    set "MISSING_DLL=1"
    echo MISSING: wintun.dll
)

REM Check for Packet.dll
if not exist "%SRC_TAURI%\Packet.dll" (
    set "MISSING_DLL=1"
    echo MISSING: Packet.dll
)

if "%MISSING_DLL%"=="1" (
    echo.
    echo ERROR: Required DLL^s are missing from easytier-gui\src-tauri\
    echo.
    echo   wintun.dll: Download from https://www.wintun.net/
    echo     1. Download the latest wintun-*.zip
    echo     2. Extract wintun\bin\amd64\wintun.dll
    echo     3. Copy to: %SRC_TAURI%\wintun.dll
    echo.
    echo   Packet.dll: Part of WinDivert, same as WinDivert64.sys
    echo     Download from: https://www.reqrypt.org/windivert.html
    echo     Or from: https://github.com/basil00/Divert/releases
    echo     1. Download WinDivert-*.zip (the binary release)
    echo     2. Extract x64\Packet.dll
    echo     3. Copy to: %SRC_TAURI%\Packet.dll
    echo     ^(Or put it in %THIRD_PARTY%\Packet.dll^)
    echo.
    exit /b 1
)
echo All runtime DLLs found.

REM Step 7: Install all workspace dependencies (root level, once)
echo.
echo [7/8] Installing workspace dependencies...
cd /d "%PROJECT_ROOT%"
call pnpm install
if %errorlevel% neq 0 (
    echo ERROR: pnpm install failed at project root.
    exit /b 1
)
echo Dependencies installed.

REM Build tauri-plugin-vpnservice
echo Building tauri-plugin-vpnservice...
cd /d "%PROJECT_ROOT%\tauri-plugin-vpnservice"
call pnpm build
if %errorlevel% neq 0 (
    echo ERROR: Build failed for tauri-plugin-vpnservice.
    exit /b 1
)

REM Build easytier-web/frontend-lib
echo Building easytier-web/frontend-lib...
cd /d "%PROJECT_ROOT%\easytier-web\frontend-lib"
call pnpm build
if %errorlevel% neq 0 (
    echo ERROR: Build failed for easytier-web/frontend-lib.
    exit /b 1
)

REM Step 8: Build easytier-gui (Tauri)
echo.
echo [8/8] Building easytier-gui...
cd /d "%PROJECT_ROOT%\easytier-gui"
call pnpm tauri init --skip-targets-install
call pnpm tauri build
if %errorlevel% neq 0 (
    echo ERROR: Tauri build failed.
    exit /b 1
)

echo copy /Y "D:\projects\yeahzhu\EasyTier\target\aarch64-linux-android\release\libapp_lib.so" "D:\projects\yeahzhu\EasyTier\easytier-gui\src-tauri\gen\android\app\src\main\jniLibs\arm64-v8a\libapp_lib.so"

echo.
echo ============================================
echo   Build completed successfully!
echo   Output: %PROJECT_ROOT%\easytier-gui\src-tauri\target\release\
echo ============================================
exit /b 0
