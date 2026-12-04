const std = @import("std");

pub fn main(init: std.process.Init) !void {
    const allocator: std.mem.Allocator = std.heap.page_allocator;

    const dir_inputs = try std.Io.Dir.cwd().openDir(init.io, "inputs", .{});
    defer dir_inputs.close(init.io);

    const file = try dir_inputs.openFile(init.io, "day4.txt", .{ .mode = .read_only });
    defer file.close(init.io);

    var buffer: [4096]u8 = undefined;
    var file_reader = file.reader(init.io, &buffer);

    var input = try parse_file(&file_reader.interface, allocator);
    defer input.deinit(allocator);

    std.debug.print("========================= ANSWER ONE ==========================\n", .{});
    try problem_one(input, allocator);

    std.debug.print("========================= ANSWER TWO ==========================\n", .{});
    try problem_two(input, allocator);
}

fn parse_file(reader: *std.Io.Reader, allocator: std.mem.Allocator) !std.ArrayList([]const u8) {
    var list: std.ArrayList([]const u8) = .empty;

    while (true) {
        const slice = try reader.takeDelimiter('\n') orelse break;
        const slice_copy = try allocator.alloc(u8, slice.len);
        @memcpy(slice_copy, slice);
        try list.append(allocator, slice_copy);
    }
    return list;
}

fn problem_one(input: std.ArrayList([]const u8), allocator: std.mem.Allocator) !void {
    var min_total: i32 = 0;
    for (input.items) |bar_code| {
        const min = try get_fewest_instructions(bar_code, allocator);
        min_total += min;
    }
    std.debug.print("{}\n", .{min_total});
}

fn problem_two(input: std.ArrayList([]const u8), allocator: std.mem.Allocator) !void {
    var flat_list: std.ArrayList(u8) = .empty;
    defer flat_list.deinit(allocator);

    for (input.items) |line| {
        try flat_list.appendSlice(allocator, line);
    }

    const bar_code = flat_list.items;
    const min = try get_fewest_instructions(bar_code, allocator);
    std.debug.print("{}\n", .{min});
}

fn get_fewest_instructions(bar_code: []const u8, allocator: std.mem.Allocator) !i32 {
    return @intCast(partition: for (1..bar_code.len + 1) |partition_size| {
        const buckets = try allocator.alloc(u8, partition_size);
        defer allocator.free(buckets);
        @memset(buckets, '?');

        for (bar_code, 0..) |c, i| {
            const bucket_pos = i % partition_size;

            if (c != '?' and buckets[bucket_pos] != '?' and buckets[bucket_pos] != c) {
                //std.debug.print("skipped partition size {} because buckets value = {c} and current char = {c}\n", .{partition_size, buckets[bucket_pos], c});
                continue :partition;
            }
            if (c != '?') buckets[bucket_pos] = c;
        }
        break :partition partition_size;
    } else unreachable);
}
