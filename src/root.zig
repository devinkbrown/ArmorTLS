// SPDX-FileCopyrightText: 2026 Devin Brown <devin.kyle.brown@gmail.com>
// SPDX-License-Identifier: AGPL-3.0-or-later

//! ArmorTLS — pure-Zig cryptographic library and TLS 1.2/1.3 stack.
//! Extracted from Onyx Server for reuse by clients (e.g. OnyxChat) and tools.
//!
//! Layout preserves onyx-server relative imports:
//!   crypto/*  ↔  proto/*  ↔  substrate/platform.zig

const std = @import("std");

pub const crypto = @import("crypto/root.zig");
pub const platform = @import("substrate/platform.zig");

// Convenience re-exports (TLS surface most consumers want)
pub const tls_client = crypto.tls_client;
pub const tls12_client = crypto.tls12_client;
pub const tls_server = crypto.tls_server;
pub const tls12_server = crypto.tls12_server;
pub const tls_record = crypto.tls_record;
pub const tls12 = crypto.tls12;
pub const x509 = crypto.x509;
pub const x509_verify = crypto.x509_verify;
pub const Secret = crypto.Secret;
pub const sasl_scram_client = crypto.sasl_scram_client;

// Wire codecs used by the TLS engines (optional direct access)
pub const proto = struct {
    pub const pem = @import("proto/pem.zig");
    pub const sni = @import("proto/sni.zig");
    pub const tls_alpn = @import("proto/tls_alpn.zig");
    pub const tls_alert = @import("proto/tls_alert.zig");
    pub const ed25519_pkcs8 = @import("proto/ed25519_pkcs8.zig");
    pub const ec_pkcs = @import("proto/ec_pkcs.zig");
    pub const rsa_pkcs = @import("proto/rsa_pkcs.zig");
};

test {
    _ = crypto;
    _ = platform;
    _ = tls_client;
    _ = tls12_client;
}
