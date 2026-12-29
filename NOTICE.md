# NOTICE

ArmorTLS is extracted from **Onyx Server**
(https://github.com/devinkbrown/onyx-server).

Copyright © 2026 Devin Brown.

Licensed under the GNU Affero General Public License v3.0 or later
(AGPL-3.0-or-later). See `LICENSE`.

Every Zig source file retains its SPDX headers from the Onyx Server tree.

This tree was last synced from Onyx Server `0.13.0+60485484` (`60485484` on
`github/main`): all of `src/crypto/` (including constant-time P-256/P-384 ECDH,
constant-time composite ECDSA + RFC 10073 composite ML-DSA, RFC 9881 ML-DSA
signing/verification/SPKI/CSR helpers, zero-alloc steady-state TLS 1.3 and
hardened TLS 1.2 in-process record engines with kTLS offload removed, mTLS
P-384 and multi-cert client chains, PQ HPKE for ECH, CT v2, Wycheproof and ACVP
KAT vectors), the TLS-facing `src/proto/` subset (including `src/proto/dns/`
and pure-Zig X.509 v3 builder `src/proto/x509_cert.zig`),
`src/substrate/platform.zig` (and `rtp_nack.zig`), and
`src/daemon/tls_certs.zig` (with `kernel_linux.zig` and
`client_socket_policy.zig`, which `tls_certs.zig` imports).
