const std = @import("std");

pub fn main(init: std.process.Init) !void {
    const allocator: std.mem.Allocator = std.heap.page_allocator;

    const dir_inputs = try std.Io.Dir.cwd().openDir(init.io, "inputs", .{});
    defer dir_inputs.close(init.io);

    const file = try dir_inputs.openFile(init.io, "day4.txt", .{ .mode = .read_only });
    defer file.close(init.io);

    var buffer: [4096]u8 = undefined;
    var file_reader = file.reader(init.io, &buffer);

    var input_one = try parse_file_one(&file_reader.interface, allocator);

    std.debug.print("========================= ANSWER ONE ==========================\n", .{});
    try problem_one(input_one, allocator);
    input_one.deinit(allocator);

    try file_reader.seekTo(0);

    var input_two = try parse_file_two(&file_reader.interface, allocator);
    std.debug.print("========================= ANSWER TWO ==========================\n", .{});
    try problem_two(input_two, allocator);
    input_two.deinit(allocator);
}

fn parse_file_one(reader: *std.Io.Reader, allocator: std.mem.Allocator) !std.ArrayList([]const u8) {
    var list: std.ArrayList([]const u8) = .empty;

    while (true) {
        const slice = try reader.takeDelimiter('\n') orelse break;
        const slice_copy = try allocator.alloc(u8, slice.len);
        @memcpy(slice_copy, slice);
        try list.append(allocator, slice_copy);
    }
    return list;
}

fn parse_file_two(reader: *std.Io.Reader, allocator: std.mem.Allocator) !std.ArrayList(u8) {
    var list: std.ArrayList(u8) = .empty;

    while (true) {
        const slice = try reader.takeDelimiter('\n') orelse break;
        try list.appendSlice(allocator, slice);
    }
    return list;
}

fn problem_one(input: std.ArrayList([]const u8), allocator: std.mem.Allocator) !void {
    var min_amount: i32 = 0;
    for (input.items) |bar_code| {
        //std.debug.print("{s}\n", .{bar_code});
        const min = partition: for (1..bar_code.len + 1) |partition_size| {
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
        } else unreachable;
        min_amount += @intCast(min);
        //std.debug.print("{}\n", .{min});
    }
    std.debug.print("{}\n", .{min_amount});
}

fn problem_two(input: std.ArrayList(u8), allocator: std.mem.Allocator) !void {
    const bar_code = input.items;
    //std.debug.print("{s}\n", .{bar_code});
    const min = partition: for (1..bar_code.len + 1) |partition_size| {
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
    } else unreachable;
    std.debug.print("{}\n", .{min});
}
