// SPDX-FileCopyrightText: 2026 Devin Brown <devin.kyle.brown@gmail.com>
// SPDX-License-Identifier: AGPL-3.0-or-later

//! ArmorTLS — pure-Zig cryptographic library and post-quantum TLS 1.3 / hardened TLS 1.2 stack.
//! Extracted from Onyx Server for reuse by clients (e.g. OnyxChat) and tools.
//!
//! Layout preserves onyx-server relative imports:
//!   crypto/*  ↔  proto/*  ↔  substrate/platform.zig

const std = @import("std");

pub const crypto = @import("crypto/root.zig");
pub const platform = @import("substrate/platform.zig");

// Convenience re-exports (TLS surface most consumers want)
pub const tls = crypto.tls;
pub const tls_client = crypto.tls_client;
pub const tls12_client = crypto.tls12_client;
pub const tls_server = crypto.tls_server;
pub const tls12_server = crypto.tls12_server;
pub const tls_record = crypto.tls_record;
pub const tls12 = crypto.tls12;
pub const x509 = crypto.x509;
pub const x509_verify = crypto.x509_verify;
pub const hpke = crypto.hpke;
pub const ech_seal = crypto.ech_seal;
pub const tls_mldsa = crypto.tls_mldsa;
pub const tls_mldsa_sign = crypto.tls_mldsa_sign;
pub const composite_mldsa = crypto.composite_mldsa;
pub const ecdh_p384 = crypto.ecdh_p384;
pub const xwing = crypto.xwing;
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
    pub const supported_groups = @import("proto/supported_groups.zig");
    pub const tls_keyshare = @import("proto/tls_keyshare.zig");
    pub const tls_signature_scheme = @import("proto/tls_signature_scheme.zig");
    pub const cert_sig_scheme = @import("proto/cert_sig_scheme.zig");
    pub const ech_config = @import("proto/ech_config.zig");
    pub const ct_v2 = @import("proto/ct_v2.zig");
    pub const svcb_rdata = @import("proto/svcb_rdata.zig");
    pub const x509_cert = @import("proto/x509_cert.zig");
};

test {
    _ = crypto;
    _ = platform;
    _ = tls_client;
    _ = tls12_client;
    _ = proto.ct_v2;
    _ = proto.svcb_rdata;
    _ = proto.x509_cert;
}
