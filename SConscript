#!python
import os

Import("env")

quic_root = Dir(".").srcnode().abspath

env.Append(CPPDEFINES=["NGTCP2_STATICLIB"])

cpp_paths = [
    os.path.join(quic_root, "include"),
    os.path.join(quic_root, "thirdparty", "boringssl", "include"),
    os.path.join(quic_root, "thirdparty", "ngtcp2", "lib", "includes"),
    os.path.join(quic_root, "thirdparty", "ngtcp2", "crypto", "includes"),
]

if env["platform"] == "windows":
    cpp_paths.append(os.path.join(quic_root, "thirdparty", "ngtcp2", "build_win", "lib", "includes"))
    env.Append(LIBPATH=[
        os.path.join(quic_root, "thirdparty", "boringssl", "build_win", "Release"),
        os.path.join(quic_root, "thirdparty", "boringssl", "build_win", "ssl", "Release"),
        os.path.join(quic_root, "thirdparty", "boringssl", "build_win", "crypto", "Release"),
        os.path.join(quic_root, "thirdparty", "ngtcp2", "build_win", "lib", "Release"),
        os.path.join(quic_root, "thirdparty", "ngtcp2", "build_win", "crypto", "boringssl", "Release"),
    ])
    env.Append(LIBS=[
        "ngtcp2_crypto_boringssl",
        "ngtcp2",
        "ssl",
        "crypto",
        "ws2_32",
        "advapi32",
        "crypt32",
    ])
elif env["platform"] in ["linux", "linuxbsd"]:
    cpp_paths.append(os.path.join(quic_root, "thirdparty", "ngtcp2", "build_linux", "lib", "includes"))
    env.Append(LIBPATH=[
        os.path.join(quic_root, "thirdparty", "boringssl", "build_linux"),
        os.path.join(quic_root, "thirdparty", "boringssl", "build_linux", "ssl"),
        os.path.join(quic_root, "thirdparty", "boringssl", "build_linux", "crypto"),
        os.path.join(quic_root, "thirdparty", "ngtcp2", "build_linux", "lib"),
        os.path.join(quic_root, "thirdparty", "ngtcp2", "build_linux", "crypto", "boringssl"),
    ])
    env.Append(LIBS=[
        "ngtcp2_crypto_boringssl",
        "ngtcp2",
        "ssl",
        "crypto",
        "pthread",
    ])

env.Append(CPPPATH=cpp_paths)

quic_sources = [
    File("src/Socket.cpp"),
    File("src/QuicConnection.cpp"),
    File("src/QuicClientCore.cpp"),
    File("src/QuicServerCore.cpp"),
]

Return("quic_sources")
