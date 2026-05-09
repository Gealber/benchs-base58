const std = @import("std");
const zbench = @import("zbench");
const gealber_base58 = @import("gealber_base58");
const sindica_base58 = @import("sindica_base58");

// Firedancer C API
// fd_base58_encode_{32,64}: bytes → NUL-terminated base58 in out (45 / 89 bytes)
// fd_base58_decode_{32,64}: NUL-terminated base58 → 32 / 64 raw bytes, NULL on error
extern fn fd_base58_encode_32(bytes: [*]const u8, opt_len: ?*c_ulong, out: [*]u8) [*]u8;
extern fn fd_base58_encode_64(bytes: [*]const u8, opt_len: ?*c_ulong, out: [*]u8) [*]u8;
extern fn fd_base58_decode_32(encoded: [*]const u8, out: [*]u8) ?[*]u8;
extern fn fd_base58_decode_64(encoded: [*]const u8, out: [*]u8) ?[*]u8;

// Pre-computed null-terminated encoded strings for firedancer decode benchmarks.
var fd_encoded_32_buf: [45]u8 = undefined;
var fd_encoded_64_buf: [89]u8 = undefined;

const input_12 = "Hello World!";
const input_32: [32]u8 = blk: {
    var buf: [32]u8 = undefined;
    for (0..32) |i| buf[i] = @intCast((i * 7 + 13) % 256);
    break :blk buf;
};
const input_64: [64]u8 = blk: {
    var buf: [64]u8 = undefined;
    for (0..64) |i| buf[i] = @intCast((i * 7 + 13) % 256);
    break :blk buf;
};
const input_128: [128]u8 = blk: {
    var buf: [128]u8 = undefined;
    for (0..128) |i| buf[i] = @intCast((i * 7 + 13) % 256);
    break :blk buf;
};

// Encoded versions of each input, populated in main() before benchmarks run.
var encoded_12_buf: [gealber_base58.encodedLen(input_12.len)]u8 = undefined;
var encoded_12: []const u8 = &.{};
var encoded_32_buf: [gealber_base58.encodedLen(input_32.len)]u8 = undefined;
var encoded_32: []const u8 = &.{};
var encoded_64_buf: [gealber_base58.encodedLen(input_64.len)]u8 = undefined;
var encoded_64: []const u8 = &.{};
var encoded_128_buf: [gealber_base58.encodedLen(input_128.len)]u8 = undefined;
var encoded_128: []const u8 = &.{};

fn benchGealberEncode12(allocator: std.mem.Allocator) void {
    _ = allocator;
    var buf: [gealber_base58.encodedLen(input_12.len)]u8 = undefined;
    _ = gealber_base58.encode(&buf, input_12) catch return;
    std.mem.doNotOptimizeAway(&buf);
}

fn benchSindicaEncode12(allocator: std.mem.Allocator) void {
    _ = allocator;
    var buf: [sindica_base58.encodedMaxSize(input_12.len)]u8 = undefined;
    _ = sindica_base58.Table.BITCOIN.encode(&buf, input_12);
    std.mem.doNotOptimizeAway(&buf);
}

fn benchGealberEncode32(allocator: std.mem.Allocator) void {
    _ = allocator;
    var buf: [gealber_base58.encodedLen(input_32.len)]u8 = undefined;
    _ = gealber_base58.encode(&buf, &input_32) catch return;
    std.mem.doNotOptimizeAway(&buf);
}

fn benchSindicaEncode32(allocator: std.mem.Allocator) void {
    _ = allocator;
    var buf: [sindica_base58.encodedMaxSize(input_32.len)]u8 = undefined;
    _ = sindica_base58.Table.BITCOIN.encode(&buf, &input_32);
    std.mem.doNotOptimizeAway(&buf);
}

fn benchGealberEncode64(allocator: std.mem.Allocator) void {
    _ = allocator;
    var buf: [gealber_base58.encodedLen(input_64.len)]u8 = undefined;
    _ = gealber_base58.encode(&buf, &input_64) catch return;
    std.mem.doNotOptimizeAway(&buf);
}

fn benchSindicaEncode64(allocator: std.mem.Allocator) void {
    _ = allocator;
    var buf: [sindica_base58.encodedMaxSize(input_64.len)]u8 = undefined;
    _ = sindica_base58.Table.BITCOIN.encode(&buf, &input_64);
    std.mem.doNotOptimizeAway(&buf);
}

fn benchGealberEncode128(allocator: std.mem.Allocator) void {
    _ = allocator;
    var buf: [gealber_base58.encodedLen(input_128.len)]u8 = undefined;
    _ = gealber_base58.encode(&buf, &input_128) catch return;
    std.mem.doNotOptimizeAway(&buf);
}

fn benchSindicaEncode128(allocator: std.mem.Allocator) void {
    _ = allocator;
    var buf: [sindica_base58.encodedMaxSize(input_128.len)]u8 = undefined;
    _ = sindica_base58.Table.BITCOIN.encode(&buf, &input_128);
    std.mem.doNotOptimizeAway(&buf);
}

fn benchGealberDecode12(allocator: std.mem.Allocator) void {
    _ = allocator;
    var buf: [gealber_base58.encodedLen(input_12.len)]u8 = undefined;
    _ = gealber_base58.decode(&buf, encoded_12) catch return;
    std.mem.doNotOptimizeAway(&buf);
}

fn benchSindicaDecode12(allocator: std.mem.Allocator) void {
    _ = allocator;
    var buf: [gealber_base58.encodedLen(input_12.len)]u8 = undefined;
    _ = sindica_base58.Table.BITCOIN.decode(&buf, encoded_12) catch return;
    std.mem.doNotOptimizeAway(&buf);
}

fn benchGealberDecode32(allocator: std.mem.Allocator) void {
    _ = allocator;
    var buf: [32]u8 = undefined;
    _ = gealber_base58.decode32(&buf, encoded_32) catch return;
    std.mem.doNotOptimizeAway(&buf);
}

fn benchSindicaDecode32(allocator: std.mem.Allocator) void {
    _ = allocator;
    var buf: [gealber_base58.encodedLen(input_32.len)]u8 = undefined;
    _ = sindica_base58.Table.BITCOIN.decode(&buf, encoded_32) catch return;
    std.mem.doNotOptimizeAway(&buf);
}

fn benchGealberDecode64(allocator: std.mem.Allocator) void {
    _ = allocator;
    var buf: [64]u8 = undefined;
    _ = gealber_base58.decode64(&buf, encoded_64) catch return;
    std.mem.doNotOptimizeAway(&buf);
}

fn benchSindicaDecode64(allocator: std.mem.Allocator) void {
    _ = allocator;
    var buf: [gealber_base58.encodedLen(input_64.len)]u8 = undefined;
    _ = sindica_base58.Table.BITCOIN.decode(&buf, encoded_64) catch return;
    std.mem.doNotOptimizeAway(&buf);
}

fn benchGealberDecode128(allocator: std.mem.Allocator) void {
    _ = allocator;
    var buf: [gealber_base58.encodedLen(input_128.len)]u8 = undefined;
    _ = gealber_base58.decode(&buf, encoded_128) catch return;
    std.mem.doNotOptimizeAway(&buf);
}

fn benchSindicaDecode128(allocator: std.mem.Allocator) void {
    _ = allocator;
    var buf: [gealber_base58.encodedLen(input_128.len)]u8 = undefined;
    _ = sindica_base58.Table.BITCOIN.decode(&buf, encoded_128) catch return;
    std.mem.doNotOptimizeAway(&buf);
}

fn benchFiredancerEncode32(allocator: std.mem.Allocator) void {
    _ = allocator;
    var buf: [45]u8 = undefined;
    _ = fd_base58_encode_32(&input_32, null, &buf);
    std.mem.doNotOptimizeAway(&buf);
}

fn benchFiredancerEncode64(allocator: std.mem.Allocator) void {
    _ = allocator;
    var buf: [89]u8 = undefined;
    _ = fd_base58_encode_64(&input_64, null, &buf);
    std.mem.doNotOptimizeAway(&buf);
}

fn benchFiredancerDecode32(allocator: std.mem.Allocator) void {
    _ = allocator;
    var buf: [32]u8 = undefined;
    _ = fd_base58_decode_32(&fd_encoded_32_buf, &buf);
    std.mem.doNotOptimizeAway(&buf);
}

fn benchFiredancerDecode64(allocator: std.mem.Allocator) void {
    _ = allocator;
    var buf: [64]u8 = undefined;
    _ = fd_base58_decode_64(&fd_encoded_64_buf, &buf);
    std.mem.doNotOptimizeAway(&buf);
}

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    const stdout: std.Io.File = .stdout();

    // encoded_12 = try gealber_base58.encode(&encoded_12_buf, input_12);
    encoded_32 = try gealber_base58.encode(&encoded_32_buf, &input_32);
    encoded_64 = try gealber_base58.encode(&encoded_64_buf, &input_64);
    // encoded_128 = try gealber_base58.encode(&encoded_128_buf, &input_128);

    // Firedancer encode produces NUL-terminated strings — use those for fd decode benchmarks.
    _ = fd_base58_encode_32(&input_32, null, &fd_encoded_32_buf);
    _ = fd_base58_encode_64(&input_64, null, &fd_encoded_64_buf);

    var bench = zbench.Benchmark.init(init.gpa, .{});
    defer bench.deinit();

    // try bench.add("gealber encode 12b", benchGealberEncode12, .{});
    // try bench.add("sindica encode 12b", benchSindicaEncode12, .{});
    try bench.add("gealber encode 32b", benchGealberEncode32, .{});
    try bench.add("sindica encode 32b", benchSindicaEncode32, .{});
    try bench.add("firedancer encode 32b", benchFiredancerEncode32, .{});
    try bench.add("gealber encode 64b", benchGealberEncode64, .{});
    try bench.add("sindica encode 64b", benchSindicaEncode64, .{});
    try bench.add("firedancer encode 64b", benchFiredancerEncode64, .{});
    // try bench.add("gealber encode 128b", benchGealberEncode128, .{});
    // try bench.add("sindica encode 128b", benchSindicaEncode128, .{});
    //
    // try bench.add("gealber decode 12b", benchGealberDecode12, .{});
    // try bench.add("sindica decode 12b", benchSindicaDecode12, .{});
    try bench.add("gealber decode 32b", benchGealberDecode32, .{});
    try bench.add("sindica decode 32b", benchSindicaDecode32, .{});
    try bench.add("firedancer decode 32b", benchFiredancerDecode32, .{});
    try bench.add("gealber decode 64b", benchGealberDecode64, .{});
    try bench.add("sindica decode 64b", benchSindicaDecode64, .{});
    try bench.add("firedancer decode 64b", benchFiredancerDecode64, .{});
    // try bench.add("gealber decode 128b", benchGealberDecode128, .{});
    // try bench.add("sindica decode 128b", benchSindicaDecode128, .{});

    try bench.run(io, stdout);
}
