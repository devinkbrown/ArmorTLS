// SPDX-FileCopyrightText: 2026 Devin Brown <devin.kyle.brown@gmail.com>
// SPDX-License-Identifier: AGPL-3.0-or-later
const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    if (target.result.ptrBitWidth() != 64) {
        std.debug.panic(
            "ArmorTLS is 64-bit only; target is {d}-bit.",
            .{target.result.ptrBitWidth()},
        );
    }

    const os_tag = target.result.os.tag;
    const needs_libc = os_tag != .linux and os_tag != .windows;

    const mod = b.addModule("armor_tls", .{
        .root_source_file = b.path("src/root.zig"),
        .target = target,
        .optimize = optimize,
        .link_libc = needs_libc,
    });

    // Library artifact for embedders that prefer linking a static lib
    const lib = b.addLibrary(.{
        .name = "armor_tls",
        .root_module = mod,
        .linkage = .static,
    });
    b.installArtifact(lib);

    const unit_tests = b.addTest(.{
        .root_module = mod,
    });
    const run_unit_tests = b.addRunArtifact(unit_tests);
    const test_step = b.step("test", "Run ArmorTLS unit tests");
    test_step.dependOn(&run_unit_tests.step);

    // Fast semantic check without emitting a full test binary run path
    const check = b.addLibrary(.{
        .name = "armor_tls_check",
        .root_module = mod,
        .linkage = .static,
    });
    const check_step = b.step("check", "Semantic analysis only");
    check_step.dependOn(&check.step);
}
