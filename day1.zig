const std = @import("std");

pub fn main(init: std.process.Init) !void {
    const allocator: std.mem.Allocator = std.heap.page_allocator;

    const dir_inputs = try std.Io.Dir.cwd().openDir(init.io, "inputs", .{});
    defer dir_inputs.close(init.io);

    const file_one = try dir_inputs.openFile(init.io, "day1_1.txt", .{ .mode = .read_only });
    defer file_one.close(init.io);

    var buffer: [4096]u8 = undefined;
    var file_reader = file_one.reader(init.io, &buffer);

    const input = try parse_file(&file_reader.interface, allocator);

    try problem_one(input, allocator);

    try problem_two(input, allocator);
}

fn parse_file(reader: *std.Io.Reader, allocator: std.mem.Allocator) !std.ArrayList([]const u8) {
    var list: std.ArrayList([]const u8) = .empty;

    while (true) {
        const slice = try reader.takeDelimiter('\n') orelse break;
        const slice_copy = try allocator.alloc(u8, slice.len);
        @memcpy(slice_copy, slice);
        try list.append(allocator, slice_copy);
        //std.debug.print("{s}\n", .{slice});
        //if (std.mem.eql(u8, list.last().?, "838")) std.debug.print("found 648\n", .{});
    }

    //std.debug.print("AFTER WHILE ---------------\n", .{});
    //for (list.items) |id| {
    //    std.debug.print("{s}\n", .{id});
    //}

    return list;
}

const IdCount = struct { id: []const u8, count: u32 };

fn problem_one(input: std.ArrayList([]const u8), allocator: std.mem.Allocator) !void {
    var map: std.StringHashMap(u32) = .init(allocator);
    defer map.deinit();

    for (input.items) |id| {
        const old_entry = try map.getOrPutValue(id, 0);
        try map.put(id, old_entry.value_ptr.* + 1);
        //if (std.mem.eql(u8, id, "648")) std.debug.print("found 648\n", .{});
    }

    var top_three: [3]IdCount = @splat(.{ .id = "", .count = 0 });

    var iterator = map.iterator();

    while (iterator.next()) |entry| {
        //std.debug.print("id: {s}, count: {}\n", .{entry.key_ptr.*, entry.value_ptr.*});
        var candidate = IdCount{ .id = entry.key_ptr.*, .count = entry.value_ptr.* };

        for (&top_three) |*item| {
            if (item.count < candidate.count) {
                const temp = item.*;
                item.* = candidate;
                candidate = temp;
            }
        }
    }

    std.debug.print("========================= ANSWER ONE ==========================\n", .{});
    //for (top_three[0..3]) |idcount| {
    //    std.debug.print("{s}, {}\n", idcount);
    //}

    var mult: i32 = 1;
    for (top_three) |idcount| {
        mult = mult * try std.fmt.parseInt(i32, idcount.id, 10);
    }
    std.debug.print("{}\n", .{mult});

    //const parseInt = std.fmt.parseInt;

    //return try parseInt(i32, top_three[0].id, 10) * try parseInt(i32, top_three[1].id, 10) * try parseInt(i32, top_three[2].id, 10);
}

fn problem_two(input: std.ArrayList([]const u8), allocator: std.mem.Allocator) !void {
    var map: std.StringHashMap(u32) = .init(allocator);
    defer map.deinit();

    for (input.items) |id| {
        const old_entry = try map.getOrPutValue(id, 0);
        try map.put(id, old_entry.value_ptr.* + 1);
        //if (std.mem.eql(u8, id, "648")) std.debug.print("found 648\n", .{});
    }

    var bottom_three: [3]IdCount = @splat(.{ .id = "", .count = 999999 });

    var iterator = map.iterator();

    while (iterator.next()) |entry| {
        //std.debug.print("id: {s}, count: {}\n", .{entry.key_ptr.*, entry.value_ptr.*});
        var candidate = IdCount{ .id = entry.key_ptr.*, .count = entry.value_ptr.* };

        for (&bottom_three) |*item| {
            if (item.count > candidate.count) {
                const temp = item.*;
                item.* = candidate;
                candidate = temp;
            }
        }
    }

    std.debug.print("========================= ANSWER TWO ==========================\n", .{});

    var mult: i32 = 1;
    for (bottom_three) |idcount| {
        mult = mult * try std.fmt.parseInt(i32, idcount.id, 10);
    }
    std.debug.print("{}\n", .{mult});
    //const parseInt = std.fmt.parseInt;

    //return try parseInt(i32, top_three[0].id, 10) * try parseInt(i32, top_three[1].id, 10) * try parseInt(i32, top_three[2].id, 10);
}
