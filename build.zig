const std = @import("std");

pub fn build(b: *std.Build) void {
    const debug = b.option(bool, "xmdebug", "Enable XM debug mode") orelse false;
    var target = std.Target.Query{
        .cpu_arch = .thumb,
        .cpu_model = .{ .explicit = &std.Target.arm.cpu.arm7tdmi },
        .os_tag = .freestanding,
    };
    target.cpu_features_add.addFeature(@backingInt(std.Target.arm.Feature.thumb_mode));
    const module = b.addModule("maxmod", .{
        .root_source_file = b.path("src/maxmod.zig"),
        .target = b.resolveTargetQuery(target),
        .optimize = .fast,
    });
    configure(b, module, debug);
}

/// Each ROM supplies its own gba import and compilation settings.
pub fn createModule(b: *std.Build, gba: *std.Build.Module, debug: bool) *std.Build.Module {
    const module = b.createModule(.{
        .root_source_file = b.path("src/maxmod.zig"),
        .target = gba.resolved_target,
        .optimize = gba.optimize,
    });
    module.addImport("gba", gba);
    configure(b, module, debug);
    return module;
}

fn configure(b: *std.Build, module: *std.Build.Module, debug: bool) void {
    const options = b.addOptions();
    options.addOption(bool, "xm_debug", debug);
    module.addOptions("build_options", options);
    // The mixer uses #define register aliases.
    module.addCSourceFile(.{
        .file = b.path("src/mixer_asm.s"),
        .language = .assembly_with_preprocessor,
    });
}
