#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BORINGSSL_DIR="$ROOT_DIR/thirdparty/boringssl"
BORINGSSL_BUILD="$BORINGSSL_DIR/build_linux"
NGTCP2_DIR="$ROOT_DIR/thirdparty/ngtcp2"
NGTCP2_BUILD="$NGTCP2_DIR/build_linux"
JOBS="$(nproc 2>/dev/null || echo 4)"

echo "=== [1/2] Building BoringSSL (Release) ==="
cmake -S "$BORINGSSL_DIR" -B "$BORINGSSL_BUILD" \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_POSITION_INDEPENDENT_CODE=ON \
    -DBUILD_TESTING=OFF
cmake --build "$BORINGSSL_BUILD" --target ssl crypto -j "$JOBS"

SSL_LIB="$BORINGSSL_BUILD/libssl.a"
CRYPTO_LIB="$BORINGSSL_BUILD/libcrypto.a"
if [ ! -f "$SSL_LIB" ]; then
    SSL_LIB="$BORINGSSL_BUILD/ssl/libssl.a"
    CRYPTO_LIB="$BORINGSSL_BUILD/crypto/libcrypto.a"
fi

echo "=== [2/2] Building ngtcp2 + ngtcp2_crypto_boringssl (Release) ==="
cmake -S "$NGTCP2_DIR" -B "$NGTCP2_BUILD" \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_POSITION_INDEPENDENT_CODE=ON \
    -DENABLE_BORINGSSL=ON \
    -DENABLE_OPENSSL=OFF \
    -DENABLE_SHARED_LIB=OFF \
    -DENABLE_STATIC_LIB=ON \
    -DENABLE_LIB_ONLY=ON \
    -DBUILD_TESTING=OFF \
    -DBORINGSSL_INCLUDE_DIR="$BORINGSSL_DIR/include" \
    -DBORINGSSL_SSL_LIBRARY="$SSL_LIB" \
    -DBORINGSSL_CRYPTO_LIBRARY="$CRYPTO_LIB"
cmake --build "$NGTCP2_BUILD" -j "$JOBS"

echo "=== Done! Static libraries built successfully. ==="
