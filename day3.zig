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
    try problem_one(input, allocator);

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

fn problem_one(input: std.ArrayList([]const u8), allocator: std.mem.Allocator) !void {

    var number_of_squares: u32 = 0;

    for (input.items, 0..) |line, line_index| {
        var tree_positions: std.ArrayList(usize) = .empty;
        for (line, 0..) |c, i| {
            if (c == '#') {
                try tree_positions.append(allocator, i);
            }
        }
        
        var i: u32 = 0;
        while (i < tree_positions.items.len) : (i += 1) {
            var j: u32 = i + 1;
            while (j < tree_positions.items.len) : (j += 1) {
                const square_size = tree_positions.items[j] - tree_positions.items[i];
                const bottom_side_index = line_index + square_size;
                if (bottom_side_index >= input.items.len) {
                    break;
                } else {
                    const bottom_side = input.items[bottom_side_index];
                    if (bottom_side[tree_positions.items[i]] == '#' and bottom_side[tree_positions.items[j]] == '#') {
                        number_of_squares += 1;
                    }
                }
            }
        }
    }

    std.debug.print("{}\n", .{number_of_squares});
}
