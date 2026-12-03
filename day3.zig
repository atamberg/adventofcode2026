const std = @import("std");

pub fn main(init: std.process.Init) !void {
    const allocator: std.mem.Allocator = std.heap.page_allocator;

    const dir_inputs = try std.Io.Dir.cwd().openDir(init.io, "inputs", .{});
    defer dir_inputs.close(init.io);

    const file_one = try dir_inputs.openFile(init.io, "day3.txt", .{ .mode = .read_only });
    defer file_one.close(init.io);

    var buffer: [4096]u8 = undefined;
    var file_reader = file_one.reader(init.io, &buffer);

    const input = try parse_file(&file_reader.interface, allocator);

    std.debug.print("========================= ANSWER ONE ==========================\n", .{});
    problem_one(input);

    //std.debug.print("========================= ANSWER TWO ==========================\n", .{});
    //try problem_two(input, allocator);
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

fn problem_one(input: std.ArrayList([]const u8)) void {
    for (input.items) |line| {
        std.debug.print("{s}\n", .{line});
    }
}
