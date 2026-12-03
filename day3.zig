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

fn problem_two(input: std.ArrayList([]const u8), allocator: std.mem.Allocator) !void {
    var number_of_squares: u32 = 0;

    for (input.items, 0..) |line, line_index| {
        for (0..input.items.len) |tilt| {
            var top_left_positions: std.ArrayList(usize) = .empty;
            defer top_left_positions.deinit(allocator);

            var top_right_positions: std.ArrayList(usize) = .empty;
            defer top_right_positions.deinit(allocator);

            if (line_index + tilt >= input.items.len) break;

            for (line, 0..) |c, i| {
                if (c == '#' and i >= tilt) {
                    try top_left_positions.append(allocator, i);
                }
            }

            if (top_left_positions.items.len == 0) break;

            for (input.items[line_index + tilt], 0..) |c, i| {
                if (c == '#' and i > top_left_positions.items[0]) {
                    try top_right_positions.append(allocator, i);
                    //std.debug.print("tilt: {}, pos_l: {}, pos_r: {}\n", .{tilt, top_left_positions.items[0], i});
                }
            }

            if (top_right_positions.items.len == 0) continue;

            var i: u32 = 0;
            while (i < top_left_positions.items.len) : (i += 1) {
                if (top_left_positions.items[i] < tilt) continue;

                var j: u32 = 0;
                while (j < top_right_positions.items.len) : (j += 1) {
                    //std.debug.print("{}, {}\n", .{top_left_positions.items[i], top_right_positions.items[j]});
                    if (top_left_positions.items[i] >= top_right_positions.items[j]) continue;
                    const horizontal_diff = top_right_positions.items[j] - top_left_positions.items[i];
                    std.debug.assert(horizontal_diff > 0);

                    if (line_index + tilt + horizontal_diff >= input.items.len) break;

                    const bottom_left_line = input.items[line_index + horizontal_diff];
                    const bottom_right_line = input.items[line_index + tilt + horizontal_diff];
                    //std.debug.print("{s}\n", .{bottom_left_line});
                    //std.debug.print("{s}\n", .{bottom_right_line});

                    if (bottom_left_line[top_left_positions.items[i] - tilt] == '#' and bottom_right_line[top_right_positions.items[j] - tilt] == '#') {
                        number_of_squares += 1;
                    }
                }
            }
        }
    }

    std.debug.print("{}\n", .{number_of_squares});
}
