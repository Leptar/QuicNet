# QuicNet

A lightweight, engine-agnostic C++ QUIC client/server transport library built on top of [ngtcp2](https://github.com/ngtcp2/ngtcp2) and [BoringSSL](https://github.com/google/boringssl).

Designed for real-time applications and game networking, `QuicNet` provides a clean C++ core (`namespace quicnet`) with zero engine dependencies, supporting both unreliable datagrams and reliable ordered streams over a single encrypted TLS 1.3 / QUIC connection.

## Features

- **Pure C++ Core (`namespace quicnet`)** — No engine or framework dependencies; easy to embed as a Git submodule.
- **Unreliable Datagrams (RFC 9221)** — Low-latency delivery with PMTU-safe payload sizing (`get_max_datagram_payload()`).
- **Reliable Streams** — Length-prefixed message framing with per-stream reassembly and congestion-aware outbound queuing.
- **TLS 1.3 Encryption** — Powered by BoringSSL with custom ALPN negotiation (`godot-quic`).
- **Zero-Copy Send API** — Accepts raw `(const uint8_t* data, size_t len)` buffers directly.
- **Cross-Platform** — Supports Windows (Winsock2) and Linux (POSIX sockets).
- **SCons Ready** — Includes a reusable `SConscript` for drop-in integration into SCons-based projects (e.g., GDExtension).

## Architecture

```text
QuicNet/
├── include/quicnet/
│   ├── Socket.h           # Cross-platform RAII UDP socket
│   ├── QuicTime.h         # Monotonic nanosecond clock (std::chrono::steady_clock)
│   ├── QuicConnection.h   # Per-peer ngtcp2 + BoringSSL state machine
│   ├── QuicClientCore.h   # Client lifecycle, polling & callbacks
│   └── QuicServerCore.h   # Multi-peer server, CID routing & broadcast
├── src/                   # Implementations
├── thirdparty/
│   ├── boringssl/         # TLS 1.3 & crypto backend (submodule)
│   └── ngtcp2/            # QUIC protocol implementation (submodule)
└── SConscript             # Reusable SCons build integration
```

## Quick Start

### Clone with Submodules

```bash
git clone --recursive https://github.com/Leptar/QuicNet.git
```

### Add as a Submodule

```bash
git submodule add https://github.com/Leptar/QuicNet.git thirdparty/QuicNet
git submodule update --init --recursive
```

### Building Third-Party Dependencies

`BoringSSL` and `ngtcp2` are built as static libraries via CMake into platform-specific build folders (`build_win` on Windows, `build_linux` on Linux). See `scripts/` for automated build helpers.

### SCons Integration

In your project's `SConstruct`:

```python
quic_sources = SConscript("thirdparty/QuicNet/SConscript", exports="env")
sources += quic_sources
```

## Usage Overview

```cpp
#include <quicnet/QuicClientCore.h>

quicnet::QuicClientCore client;
quicnet::QuicClientCallbacks callbacks;
callbacks.on_connected = []() { /* ... */ };
callbacks.on_packet_received = [](int channel, const uint8_t* data, size_t len, bool reliable) {
    /* ... */
};
client.set_callbacks(callbacks);
client.connect("127.0.0.1", 4242);

// Call regularly in your main loop:
client.poll();
```

## Projects Using QuicNet

- [QuicNetworkGodot](https://github.com/Leptar/QuicNetworkGodot) — Godot 4 GDExtension exposing `QuicClient` and `QuicServer` nodes.
- [Networld](https://github.com/Leptar/Networld) — Modular ECS-based networking framework for Godot.

## License

This project is licensed under the MIT License — see the [LICENSE](LICENSE) file for details.
