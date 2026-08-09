@echo off

cd /d d:\projects\yeahzhu\EasyTier\easytier-web\frontend-lib 
call pnpm build

cd /d d:\projects\yeahzhu\EasyTier\easytier-gui
call pnpm build
call cargo build --package easytier-gui --manifest-path src-tauri\Cargo.toml --target aarch64-linux-android --features tauri/custom-protocol --lib --release

copy /Y "..\target\aarch64-linux-android\release\libapp_lib.so" "src-tauri\gen\android\app\src\main\jniLibs\arm64-v8a\libapp_lib.so"

cd src-tauri\gen\android
call gradlew.bat assembleArm64Release -x rustBuildUniversalRelease -x rustBuildArm64Release -x rustBuildArmRelease -x rustBuildX86Release -x rustBuildX86_64Release

cd /d d:\projects\yeahzhu\EasyTier\easytier-gui
echo adb devices
echo slbrowser://inspect/#devices
