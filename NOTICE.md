# NOTICE

ArmorTLS is extracted from **Onyx Server**
(https://github.com/devinkbrown/onyx-server).

Copyright © 2026 Devin Brown.

Licensed under the GNU Affero General Public License v3.0 or later
(AGPL-3.0-or-later). See `LICENSE`.

Every Zig source file retains its SPDX headers from the Onyx Server tree.

This tree was last synced from Onyx Server `0.7.0` (`9ebe6083` on
`github/main`): `src/crypto`, the TLS-facing `src/proto` subset, and
`src/substrate/platform.zig`. `src/daemon/tls_certs.zig` is included because
an Armor x509-verify test imports the daemon bootstrap helper.
