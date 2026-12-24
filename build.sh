#!/usr/bin/env bash
set -euo pipefail

MIN_API="${MIN_API:-21}"
USE_AML_SDK="${USE_AML_SDK:-OFF}"
AML_SDK_DIR="${AML_SDK_DIR:-}"

# Auto-detect Android NDK
NDK="${ANDROID_NDK_HOME:-${ANDROID_NDK_ROOT:-${ANDROID_NDK_LATEST_HOME:-}}}"
if [[ -z "${NDK}" ]]; then
    for candidate in \
        "$HOME/Android/Sdk/ndk/27.2.12479018" \
        "$HOME/Android/Sdk/ndk/27.1.12297006" \
        "/opt/android-ndk" \
        "/usr/local/lib/android/sdk/ndk/27.2.12479018"; do
        if [[ -d "${candidate}" ]]; then
            NDK="${candidate}"
            break
        fi
    done
fi

if [[ -z "${NDK}" || ! -f "${NDK}/build/cmake/android.toolchain.cmake" ]]; then
    echo "[ERROR] Android NDK tidak ditemukan. Set ANDROID_NDK_HOME=/path/ke/android-ndk-r27c" >&2
    exit 1
fi

echo "[INFO] Menggunakan NDK: ${NDK}"
echo "[INFO] MIN_API=${MIN_API} USE_AML_SDK=${USE_AML_SDK}"

rm -rf dist
mkdir -p dist/armeabi-v7a dist/arm64-v8a

STRIP_BIN=""
for p in "${NDK}/toolchains/llvm/prebuilt/linux-x86_64/bin/llvm-strip" \
         "${NDK}/toolchains/llvm/prebuilt/darwin-x86_64/bin/llvm-strip" \
         "${NDK}/toolchains/llvm/prebuilt/linux-aarch64/bin/llvm-strip"; do
    if [[ -x "${p}" ]]; then
        STRIP_BIN="${p}"
        break
    fi
done

build_abi() {
    local ABI="$1"
    local BUILD_DIR="build/${ABI}"
    local OUT_DIR="dist/${ABI}"

    cmake -S . -B "${BUILD_DIR}" \
        -G Ninja \
        -DCMAKE_TOOLCHAIN_FILE="${NDK}/build/cmake/android.toolchain.cmake" \
        -DANDROID_ABI="${ABI}" \
        -DANDROID_PLATFORM="android-${MIN_API}" \
        -DANDROID_STL=c++_static \
        -DCMAKE_BUILD_TYPE=Release \
        -DUSE_AML_SDK="${USE_AML_SDK}" \
        -DAML_SDK_DIR="${AML_SDK_DIR}"

    cmake --build "${BUILD_DIR}" --parallel

    cp "${BUILD_DIR}/libVloader.so" "${OUT_DIR}/libVloader.so"
    if [[ -n "${STRIP_BIN}" ]]; then
        "${STRIP_BIN}" --strip-unneeded "${OUT_DIR}/libVloader.so"
    fi
    echo "[OK] ${OUT_DIR}/libVloader.so"
}

build_abi "armeabi-v7a"
build_abi "arm64-v8a"

cp -r plugin_layout/monetloader dist/monetloader 2>/dev/null || true

(
    cd dist
    if command -v zip >/dev/null 2>&1; then
        zip -r Vloader-MultiABI-Plugin.zip armeabi-v7a arm64-v8a monetloader
        echo "[OK] dist/Vloader-MultiABI-Plugin.zip"
    fi
)
