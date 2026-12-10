# ArmorTLS

**Pure-Zig cryptography and TLS** (TLS 1.3 + hardened TLS 1.2), extracted from
[Onyx Server](https://github.com/devinkbrown/onyx-server) for reuse by clients and tools.

- **No C interop** for crypto/TLS
- **TLS 1.3** client/server state machines (`tls_client`, `tls_server`)
- **TLS 1.2** AEAD/ECDHE-only client/server (`tls12_client`, `tls12_server`)
- X.509, OCSP, SCT, ECH, session tickets, SCRAM client helpers, PQ-capable verify paths
- License: **AGPL-3.0-or-later** (same as Onyx Server)

This package is the **Armor** stack under a stable name for out-of-tree consumers
(e.g. **OnyxChat**). It is **not** a system OpenSSL/opssl replacement with a
POSIX socket API — engines are **socketless**; you own TCP I/O.

## Requirements

- Zig **0.17.0** (same pin as Onyx Server)
- **64-bit** targets only

## Layout

```
src/
  root.zig           package entry (`armor_tls`)
  crypto/            Armor crypto + TLS engines
  proto/             TLS wire codecs (SNI, extensions, PEM, …)
  substrate/
    platform.zig     OS entropy / clocks (Linux, Windows, libc targets)
    rtp_nack.zig     imported by a platform.zig test
  daemon/
    tls_certs.zig    bootstrap helper imported by an x509-verify test
    kernel_linux.zig / client_socket_policy.zig  imported by tls_certs.zig
```

Synced from Onyx Server **0.13.0** (`6c294c19`). Relative imports stay mechanical so later
upstream merges are a directory copy.

Relative imports match Onyx Server (`crypto` ↔ `proto` ↔ `substrate`), so
upstream merges stay mechanical.

## Build

```bash
zig build check    # semantic analysis
zig build          # static library
zig build test     # unit tests (subset; some KAT vectors heavy)
```

On this machine:

```powershell
cd E:\xchat2-zig\ArmorTLS
E:\dcuo-proxy\.tools\zig-0.17\zig.exe build check
```

## Use as a dependency

### Path dependency (local)

```zig
// consumer build.zig.zon
.dependencies = .{
    .armor_tls = .{ .path = "../ArmorTLS" },
},
```

```zig
// consumer build.zig
const armor = b.dependency("armor_tls", .{
    .target = target,
    .optimize = optimize,
});
exe.root_module.addImport("armor_tls", armor.module("armor_tls"));
```

```zig
// consumer source
const armor = @import("armor_tls");
const tls_client = armor.tls_client;
// or: armor.crypto.tls_client
```

### Git dependency

```zig
.armor_tls = .{
    .url = "https://github.com/devinkbrown/ArmorTLS/archive/refs/heads/main.tar.gz",
    .hash = "…", // zig fetch --save
},
```

## Public surface (high level)

| Import | Role |
|--------|------|
| `armor_tls.tls_client` | TLS 1.3 client FSM |
| `armor_tls.tls12_client` | TLS 1.2 client FSM |
| `armor_tls.tls_server` / `tls12_server` | Server FSMs |
| `armor_tls.x509` / `x509_verify` | Certificates |
| `armor_tls.sasl_scram_client` | SCRAM-SHA-256 messages |
| `armor_tls.platform` | `realtimeMillis`, OS entropy |
| `armor_tls.crypto.*` | Full module table |

### Minimal IRC/HTTPS client sketch

```zig
var client = try armor.tls_client.Client.init(allocator, .{
    .server_name = host,
    .trust_anchors = der_roots, // DER certs
    .now_unix_seconds = @divTrunc(armor.platform.realtimeMillis(), 1000),
});
defer client.deinit();

const hello = try client.start();
defer allocator.free(hello);
try tcp.writeAll(hello);

// feed() until handshakeDone(), then encrypt()/decryptApp()
```

Ship a CA PEM bundle (e.g. Mozilla/curl `cacert.pem`); decode with `proto/pem.zig`.

## Relation to Onyx Server

| Tree | Role |
|------|------|
| `onyx-server` | Full IRC daemon + Armor in-tree |
| **ArmorTLS** | Standalone Armor library package |
| `OnyxChat` | IRC client; should depend on ArmorTLS (not whole server) |

Upstream crypto fixes should land here (or both); onyx-server can later path-depend on ArmorTLS or keep a vendored sync.

## Non-goals

- OpenSSL-compatible C ABI
- Bundled system trust store on Windows (load PEM yourself)
- Daemon reactor / `io_uring` (server-only)

## License

**AGPL-3.0-or-later**. See `LICENSE` and `NOTICE.md`.

Copyright © 2026 Devin Brown.
