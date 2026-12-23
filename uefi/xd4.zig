const std = @import("std");
const u = std.os.uefi;
const wide = std.unicode.utf8ToUtf16LeStringLiteral;
const File = u.protocol.File;
const marker = "XEON-XD4-20261221\n";
const magic = "XD4-UEFI-1\n";
var record: [1024]u8 = undefined;

fn interface(comptime T: type, handle: u.Handle) !*T {
    const bs = u.system_table.boot_services orelse return error.NoBoot;
    var p: ?*anyopaque = null;
    if (bs.handleProtocol(handle, &T.guid, &p) != .Success) return error.NoProtocol;
    return @ptrCast(@alignCast(p orelse return error.NoProtocol));
}

fn message(comptime text: []const u8) void {
    if (u.system_table.con_out) |out| _ = out.outputString(wide(text ++ "\r\n"));
}

fn cpuid(leaf: u32) [4]u32 {
    var a: u32 = undefined;
    var b: u32 = undefined;
    var c: u32 = undefined;
    var d: u32 = undefined;
    asm volatile ("cpuid"
        : [a] "={eax}" (a),
          [b] "={ebx}" (b),
          [c] "={ecx}" (c),
          [d] "={edx}" (d),
        : [leaf] "{eax}" (leaf),
          [sub] "{ecx}" (@as(u32, 0)),
        : "memory"
    );
    return .{ a, b, c, d };
}

fn msr(reg: u32) u64 {
    var lo: u32 = undefined;
    var hi: u32 = undefined;
    asm volatile ("rdmsr"
        : [lo] "={eax}" (lo),
          [hi] "={edx}" (hi),
        : [addr] "{ecx}" (reg),
        : "memory"
    );
    return (@as(u64, hi) << 32) | lo;
}

fn sample() !bool {
    @memset(&record, ' ');
    var buf = std.io.fixedBufferStream(&record);
    const w = buf.writer();
    try w.writeAll(magic);
    var rtc: u.Time = undefined;
    if (u.system_table.runtime_services.getTime(&rtc, null) == .Success)
        try w.print("rtc={d:0>4}-{d:0>2}-{d:0>2}T{d:0>2}:{d:0>2}:{d:0>2}\n", .{ rtc.year, rtc.month, rtc.day, rtc.hour, rtc.minute, rtc.second });
    const vendor = cpuid(0);
    var name = [_]u32{0} ** 12;
    if (cpuid(0x80000000)[0] >= 0x80000004) {
        inline for (0..3) |i| name[4 * i ..][0..4].* = cpuid(0x80000002 + i);
    }
    const brand = std.mem.trim(u8, std.mem.asBytes(&name), "\x00 ");
    const sig = cpuid(1);
    const vm = (sig[2] >> 31) != 0;
    try w.print("cpuid=0x{x}\napic={d}\nhypervisor={d}\n", .{ sig[0], sig[1] >> 24, @intFromBool(vm) });
    const target = !vm and vendor[1] == 0x756e6547 and vendor[3] == 0x49656e69 and vendor[2] == 0x6c65746e and
        sig[0] == 0x406f1 and sig[3] & 32 != 0 and std.mem.indexOf(u8, brand, "E5-2680 v4") != null;
    if (target) {
        // BSP only. CPUID(1) serializes before a passive BIOS_SIGN_ID read.
        // Do not clear 0x8b. Treat the upper half only as a revision indication.
        try w.writeAll("scope=E5-2680_v4_BSP\n");
        _ = cpuid(1);
        const regs = [_]u32{ 0x8b, 0xce, 0x194, 0x199, 0x1ac, 0x1ad, 0x1ae, 0x606, 0x610, 0x648, 0x649, 0x64b, 0x64c, 0x690 };
        for (regs) |reg| try w.print("0x{x}=0x{x:0>16}\n", .{ reg, msr(reg) });
    } else try w.writeAll("scope=CPUID_only\n");
    try w.writeAll("end=1\n");
    record[record.len - 1] = '\n';
    return target;
}

fn collect() !bool {
    const img = try interface(u.protocol.LoadedImage, u.handle);
    const fs = try interface(u.protocol.SimpleFileSystem, img.device_handle orelse return error.NoDisk);
    var root: *const File = undefined;
    if (fs.openVolume(&root) != .Success) return error.NoDisk;
    defer _ = root.close();
    var tag: *const File = undefined;
    if (root.open(&tag, wide("\\XEONLAB\\xd4.marker"), 1, 0) != .Success) return error.NoTag;
    defer _ = tag.close();
    var tmp: [marker.len + 1]u8 = undefined;
    var n: usize = tmp.len;
    if (tag.read(&n, &tmp) != .Success or n != marker.len or !std.mem.eql(u8, tmp[0..marker.len], marker)) return error.BadTag;
    // Replace only a preallocated record on this image's own volume.
    var slot: *const File = undefined;
    if (root.open(&slot, wide("\\XEONLAB\\PREBOOT.TXT"), 3, 0) != .Success) return error.NoSlot;
    defer _ = slot.close();
    n = record.len;
    if (slot.read(&n, &record) != .Success or n != record.len or !std.mem.startsWith(u8, &record, magic)) return error.BadSlot;
    n = 1;
    if (slot.read(&n, &tmp) != .Success or n != 0 or slot.setPosition(0) != .Success) return error.BadSlot;
    const full = try sample();
    n = record.len;
    if (slot.write(&n, &record) != .Success or n != record.len or slot.flush() != .Success) return error.Storage;
    return full;
}

pub fn main() u.Status {
    const full = collect() catch {
        message("XD4: capture unavailable. Continuing to Linux.");
        return .DeviceError;
    };
    if (full) message("XD4: BSP MSRs saved. Starting Linux.") else message("XD4: CPUID only. Starting Linux.");
    return .Success;
}
