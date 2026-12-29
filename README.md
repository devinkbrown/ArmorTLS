# ArmorTLS

**Pure-Zig post-quantum cryptography and TLS** (TLS 1.3 + hardened TLS 1.2),
extracted from [Onyx Server](https://github.com/devinkbrown/onyx-server) for
reuse by clients and tools.

- **No C interop** for crypto/TLS; **in-process record crypto only** (Linux/FreeBSD kTLS offload removed for CVE-2026-145930 / CVE-2026-143188) with zero-alloc steady-state TLS 1.3 and TLS 1.2 record seal/open paths
- **TLS 1.3** client/server state machines (`tls_client`, `tls_server`)
- **Hardened TLS 1.2** AEAD/ECDHE-only client/server (`tls12_client`, `tls12_server`), strictly classical-only with Extended Master Secret (RFC 7627) required by default
- **Post-quantum key exchange:** hybrid `X25519MLKEM768` (`0x11ec`), `SecP256r1MLKEM768` (`0x11eb`), `SecP384r1MLKEM1024` (`0x11ed`, constant-time P-384), and standalone `MLKEM512`/`768`/`1024` (`0x0200..0x0202`). `default_groups` remains `["X25519MLKEM768", "x25519", "secp256r1"]`, and standalone ML-KEM does not satisfy `tls.isHybridGroup`.
- **Post-quantum signatures:** ML-DSA-44/65/87 verification (`ml_dsa.zig`, `tls_mldsa.zig`), RFC 9881 §6 54-byte seed-only ML-DSA TLS 1.3 server signing with dual PQ/classical credential isolation (`tls_mldsa_sign.zig`; `ml_dsa.zig` remains verification-only), and opt-in RFC 10073 composite ML-DSA (`composite_mldsa.zig`, 6 profiles `0x090a..0x090f`, hedged live signing, strict SPKI binding).
- **PQ HPKE & ECH:** `X-Wing` (`0x647a`), `ML-KEM-768` (`0x0041`), and `X25519` (`0x0020`) with `HKDF-SHA256` (`0x0001`) or one-stage `SHAKE256` (`0x0011`), plus SVCB/DoT ECH discovery (`tls_ech_provision.zig`, `tls_ech_svcb.zig`, `tls_ech_resolver.zig`).
- **X.509, revocation & CT v2:** X.509 path validation with path-entry/anchor reporting, mTLS P-384 & multi-cert client chains, pure-Zig X.509 v3 certificate builder (`proto/x509_cert.zig` for P-256, Ed25519, ML-DSA-44/65/87), OCSP, CRL, SCT/CT v2 (`sct_v2.zig`, `ct_log_list.zig`, `ct_list_jws.zig`, `ct_log_store.zig`), RFC 8879 certificate compression, RFC 9345 delegated credentials, strict ALPN, session tickets, and SCRAM client helpers.
- License: **AGPL-3.0-or-later** (same as Onyx Server).

This package is the **Armor** stack under a stable name for out-of-tree
consumers (e.g. **OnyxChat**). It is **not** a system OpenSSL replacement with a
POSIX socket API — engines are **socketless**; you own TCP I/O.

See [NEWS.md](NEWS.md) for sync release notes and [NOTICE.md](NOTICE.md) for
provenance and licensing.

## Requirements

- Zig **0.17.0** (same pin as Onyx Server)
- **64-bit** targets only

## Layout

```
src/
  root.zig           package entry (`armor_tls`)
  crypto/            Armor crypto + TLS engines (incl. p384_ct, ecdh_p384,
                     tls_mldsa, tls_mldsa_sign, composite_mldsa, hpke,
                     ech_seal, tls_ech_*, sct_v2, ct_*, Wycheproof & ACVP KATs)
  proto/             TLS wire codecs (SNI, extensions, PEM, key_share,
                     supported_groups, cert_sig_scheme, ech_config, ct_v2,
                     svcb_rdata, x509_cert, ...)
    dns/             name_codec.zig, ech_answer.zig
  substrate/
    platform.zig     OS entropy / clocks (Linux, Windows, libc targets)
    rtp_nack.zig     imported by a platform.zig test
  daemon/
    tls_certs.zig    bootstrap helper imported by an x509-verify test
    kernel_linux.zig / client_socket_policy.zig  imported by tls_certs.zig
```

Synced from Onyx Server **0.13.0+60485484** (`60485484` on `github/main`).
Relative imports match Onyx Server (`crypto` ↔ `proto` ↔ `substrate`), so
upstream merges stay mechanical.

## Build and test

```bash
zig build check                   # semantic analysis
zig build                         # static library (libarmor_tls.a)
zig build test                    # unit tests (Debug)
zig build test -Doptimize=safe    # unit tests (ReleaseSafe)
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
| --- | --- |
| `armor_tls.tls` | Shared TLS policy, `default_groups`, `hybrid_only_groups`, `isHybridGroup` |
| `armor_tls.tls_client` | TLS 1.3 client FSM |
| `armor_tls.tls12_client` | TLS 1.2 client FSM |
| `armor_tls.tls_server` / `tls12_server` | Server FSMs (dual PQ/classical creds on TLS 1.3; classical-only on TLS 1.2) |
| `armor_tls.x509` / `x509_verify` | Certificates and validated-path verification |
| `armor_tls.hpke` / `ech_seal` | PQ HPKE (`X-Wing`, `ML-KEM-768`, `X25519`, `SHAKE256`, `HKDF-SHA256`) and ECH sealing |
| `armor_tls.tls_mldsa` / `tls_mldsa_sign` | ML-DSA TLS 1.3 verification and RFC 9881 §6 seed-only signing |
| `armor_tls.composite_mldsa` | Opt-in RFC 10073 composite ML-DSA (6 profiles, hedged signing, SPKI binding) |
| `armor_tls.ecdh_p384` / `xwing` | Constant-time P-384 ECDH and X-Wing hybrid KEM |
| `armor_tls.sasl_scram_client` | SCRAM-SHA-256 messages |
| `armor_tls.platform` | `realtimeMillis`, OS entropy |
| `armor_tls.proto.*` | `pem`, `sni`, `tls_alpn`, `tls_alert`, `ed25519_pkcs8`, `ec_pkcs`, `rsa_pkcs`, `supported_groups`, `tls_keyshare`, `tls_signature_scheme`, `cert_sig_scheme`, `ech_config`, `ct_v2`, `svcb_rdata`, `x509_cert` |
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
| --- | --- |
| `onyx-server` | Full IRC daemon + Armor in-tree |
| **ArmorTLS** | Standalone Armor library package |
| `OnyxChat` | IRC client; depends on ArmorTLS (not whole server) |

Upstream crypto fixes should land in Onyx Server and sync here cleanly.

## Non-goals

- OpenSSL-compatible C ABI
- Bundled system trust store on Windows (load PEM yourself)
- Daemon reactor / `io_uring` (server-only)

## License

**AGPL-3.0-or-later**. See `LICENSE` and `NOTICE.md`.

Copyright © 2026 Devin Brown.
