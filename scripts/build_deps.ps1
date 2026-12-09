param(
    [string]$Generator = "Visual Studio 17 2022",
    [string]$Arch = "x64",
    [string]$Config = "Release"
)

$ErrorActionPreference = "Stop"

$RootDir = Split-Path -Parent $PSScriptRoot
$BoringSslDir = Join-Path $RootDir "thirdparty\boringssl"
$BoringSslBuild = Join-Path $BoringSslDir "build_win"
$Ngtcp2Dir = Join-Path $RootDir "thirdparty\ngtcp2"
$Ngtcp2Build = Join-Path $Ngtcp2Dir "build_win"

Write-Host "=== [1/2] Building BoringSSL ($Config, /MT) ===" -ForegroundColor Cyan
cmake -S $BoringSslDir -B $BoringSslBuild -G $Generator -A $Arch `
    -DCMAKE_POLICY_DEFAULT_CMP0091=NEW `
    -DCMAKE_MSVC_RUNTIME_LIBRARY=MultiThreaded `
    -DBUILD_TESTING=OFF
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

cmake --build $BoringSslBuild --config $Config --target ssl crypto --parallel
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

$SslLib = Join-Path $BoringSslBuild "$Config\ssl.lib"
$CryptoLib = Join-Path $BoringSslBuild "$Config\crypto.lib"
if (-not (Test-Path $SslLib)) {
    $SslLib = Join-Path $BoringSslBuild "ssl\$Config\ssl.lib"
    $CryptoLib = Join-Path $BoringSslBuild "crypto\$Config\crypto.lib"
}

Write-Host "=== [2/2] Building ngtcp2 + ngtcp2_crypto_boringssl ($Config, /MT) ===" -ForegroundColor Cyan
cmake -S $Ngtcp2Dir -B $Ngtcp2Build -G $Generator -A $Arch `
    -DCMAKE_POLICY_DEFAULT_CMP0091=NEW `
    -DCMAKE_MSVC_RUNTIME_LIBRARY=MultiThreaded `
    -DENABLE_BORINGSSL=ON `
    -DENABLE_OPENSSL=OFF `
    -DENABLE_SHARED_LIB=OFF `
    -DENABLE_STATIC_LIB=ON `
    -DENABLE_LIB_ONLY=ON `
    -DBUILD_TESTING=OFF `
    -DBORINGSSL_INCLUDE_DIR="$($BoringSslDir.Replace('\','/'))/include" `
    -DBORINGSSL_SSL_LIBRARY="$($SslLib.Replace('\','/'))" `
    -DBORINGSSL_CRYPTO_LIBRARY="$($CryptoLib.Replace('\','/'))"
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

cmake --build $Ngtcp2Build --config $Config --parallel
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

Write-Host "=== Done! Static libraries built successfully. ===" -ForegroundColor Green
