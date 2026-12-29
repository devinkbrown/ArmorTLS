# ArmorTLS — NEWS

Release notes for the standalone pure-Zig ArmorTLS package synced from
[Onyx Server](https://github.com/devinkbrown/onyx-server). Newest first.

## v0.3.0 (2026-12-29) — Sync from Onyx Server 0.13.0+60485484

- **Kernel TLS (kTLS) offload removed (security):** Removed all Linux/FreeBSD
  kTLS record offload paths from `tls12.zig`, `tls12_server.zig`, and
  `tls_server.zig` (mitigating CVE-2026-145930 and CVE-2026-143188). All record
  encryption and decryption runs in-process in Armor.
- **Zero-alloc steady-state TLS 1.3 & TLS 1.2 record path:** Synced steady-state
  zero-allocation record seal/open paths across `tls_server.zig`, `tls12.zig`,
  and `tls12_server.zig`.
- **Constant-time composite ECDSA, secret zeroization, and ML-DSA hardening:**
  Synced constant-time composite ECDSA P-256/P-384 signing in
  `composite_mldsa.zig`, fail-closed SPKI checks and secret zeroization in
  `x509.zig`, `tls_client.zig`, and `tls_server.zig`, and ML-DSA abort control.
- **mTLS P-384 & multi-cert client chains:** Synced P-384 and multi-certificate
  client chain verification in `tls_server.zig`, `tls12_server.zig`, and
  `x509.zig`.
- **RFC 9881 ML-DSA SPKI/CSR & pure-Zig X.509 v3 certificate builder:** Synced
  ML-DSA-44/65/87 SPKI encoding and CSR signing helpers in
  `src/crypto/tls_mldsa_sign.zig`, and added `src/proto/x509_cert.zig`
  (re-exported as `armor_tls.proto.x509_cert`) for building self-signed and CA
  X.509 v3 certificates with ECDSA P-256, Ed25519, or ML-DSA-44/65/87.
- **Verification:** Zig `0.17.0` — `zig fmt --check src/`, `zig build check`,
  `zig build`, Debug `zig build test` (`1,502/1,509` passed, `7` skipped, `0`
  failed), and ReleaseSafe `zig build test -Doptimize=safe` (`1,502/1,509`
  passed, `7` skipped, `0` failed).

## v0.2.0 (2026-12-21) — Sync from Onyx Server 0.13.0+8e945617ce8a (`385dba39`)

- **Post-quantum hybrid & standalone key exchange:** Added constant-time P-384
  ECDH (`src/crypto/p384_ct.zig`, `src/crypto/ecdh_p384.zig`),
  `SecP256r1MLKEM768` (`0x11eb`), `SecP384r1MLKEM1024` (`0x11ed`), and
  standalone `MLKEM512`/`MLKEM768`/`MLKEM1024` (`0x0200..0x0202`).
  `default_groups` stays `["X25519MLKEM768", "x25519", "secp256r1"]`, and
  standalone ML-KEM is excluded from `tls.isHybridGroup`.
- **ML-DSA TLS 1.3 signing & dual PQ/classical credentials:** Added
  `src/crypto/tls_mldsa.zig` and `src/crypto/tls_mldsa_sign.zig` (RFC 9881 §6
  54-byte seed-only PKCS#8 parser, SPKI binding, pure empty-context hedged
  signing with OS entropy and self-verification). `src/crypto/ml_dsa.zig` stays
  verification-only. Classical OCSP staples and delegated credentials are
  isolated from secondary PQ chains (`use_pq_cert`), and TLS 1.2 stays
  strictly classical-only.
- **RFC 10073 composite ML-DSA:** Added `src/crypto/composite_mldsa.zig`
  covering all 6 profiles (`0x090a..0x090f`, OIDs
  `1.3.6.1.5.5.7.6.{39,40,45,46,48,49}`), absent AlgorithmIdentifier parameters
  enforcement, canonical DER length checks, `CompositeAlgorithmSignatures2025`
  framing, strict AND-verification, hedged live signing, and SPKI binding
  (opt-in; `default_signature_schemes` unchanged).
- **Post-quantum HPKE & ECH discovery:** Extended `src/crypto/hpke.zig`,
  `src/crypto/ech_seal.zig`, and `src/proto/ech_config.zig` with `ML-KEM-768`
  (`0x0041`), `X-Wing` (`0x647a`), and one-stage `SHAKE256` (`0x0011`)
  alongside classical `X25519` + `HKDF-SHA256`, with `defer secureZero(&shared)`
  on decap. Synced `tls_ech_provision.zig`, `tls_ech_svcb.zig`,
  `tls_ech_resolver.zig`, `tls_ech_resolver_tests.zig`, `svcb_rdata.zig`,
  `src/proto/dns/name_codec.zig`, and `src/proto/dns/ech_answer.zig`.
- **CT v2, validated path reporting, and TLS hardening:** Synced
  `src/crypto/sct_v2.zig`, `ct_log_list.zig`, `ct_list_jws.zig`,
  `ct_log_store.zig`, `tls_local_issuer.zig`, and `src/proto/ct_v2.zig`, plus
  strict ALPN (alert 120 on disjoint enabled offers), validated path metadata,
  RFC 8879 certificate compression thresholds, RFC 9345 delegated credentials,
  and all Onyx Server `8e945617` security audit fixes.
- **Exports:** Added top-level re-exports in `src/root.zig` for `tls`, `hpke`,
  `ech_seal`, `tls_mldsa`, `tls_mldsa_sign`, `composite_mldsa`, `ecdh_p384`,
  `xwing`, and `proto.{supported_groups,tls_keyshare,tls_signature_scheme,cert_sig_scheme,ech_config,ct_v2,svcb_rdata}`.
- **Verification:** Zig `0.17.0` — `zig build check`, `zig build`, Debug
  `zig build test` (`1,470/1,476` passed, `6` skipped, `0` failed), and
  ReleaseSafe `zig build test -Doptimize=safe` (`1,470/1,476` passed, `6`
  skipped, `0` failed). Automated `v*` GitHub releases added in
  `.github/workflows/release.yml`.

## 2026-12-10 — Sync from Onyx Server 0.13.0 (`6c294c19`)

- Synced `src/crypto/` (including `pq_sign.zig`, `p256_ct.zig`,
  `tls_handshake_reassembly.zig`, `windows_chain_policy.zig`, Wycheproof KAT
  vectors), TLS-facing `src/proto/`, `src/substrate/platform.zig` (and
  `rtp_nack.zig`), and `src/daemon/tls_certs.zig` (with `kernel_linux.zig` and
  `client_socket_policy.zig`).
- Included TLS 1.2/1.3 & resumption binding fixes, constant-time RSA & P-256
  operations, CRL/OCSP/SCT/X.509 hardening, DRBG OS-entropy hardening, TreeKEM
  & Double Ratchet fixes, and Mooring ephemeral X-Wing + hybrid Ed25519/ML-DSA-65
  auth.
- Verified with Zig 0.17.0: `zig build check`, `zig build`, Debug and
  ReleaseSafe `zig build test` (`1275/1278` passed, `3` skipped).
