const std = @import("std");

pub fn main(init: std.process.Init) !void {
    const allocator: std.mem.Allocator = std.heap.page_allocator;

    const dir_inputs = try std.Io.Dir.cwd().openDir(init.io, "inputs", .{});
    defer dir_inputs.close(init.io);

    const file_one = try dir_inputs.openFile(init.io, "day2.txt", .{ .mode = .read_only });
    defer file_one.close(init.io);

    var buffer: [4096]u8 = undefined;
    var file_reader = file_one.reader(init.io, &buffer);

    const input = try parse_file(&file_reader.interface, allocator);

    std.debug.print("========================= ANSWER ONE ==========================\n", .{});
    try problem_one(input);

    std.debug.print("========================= ANSWER TWO ==========================\n", .{});
    try problem_two(input, allocator);
}

fn parse_file(reader: *std.Io.Reader, allocator: std.mem.Allocator) ![]const u8 {

    const slice = (try reader.takeDelimiter('\n')).?;
    const slice_copy = try allocator.alloc(u8, slice.len);
    @memcpy(slice_copy, slice);
    //std.debug.print("{s}\n", .{slice_copy});
    return slice_copy;
    //if (std.mem.eql(u8, list.last().?, "838")) std.debug.print("found 648\n", .{});

    //std.debug.print("AFTER WHILE ---------------\n", .{});
    //for (list.items) |id| {
    //    std.debug.print("{s}\n", .{id});
    //}
}

fn problem_one(input: []const u8) !void {

    var distance: i32 = 0;
    var head_pos: i32 = 0;

    loop: for (input) |c| {
        var shift = switch (c) {
            'r' => @as(i32,0),
            'o' => 1,
            'y' => 2,
            'g' => 3,
            'b' => 4,
            'v' => 5,
            else => break :loop,
        } - head_pos;

        shift = if (shift <= 0) shift + 6 else shift;
        //std.debug.print("{}\n", .{shift});
        distance = distance + shift;
        head_pos = @mod(head_pos + shift, 6);
    }


    std.debug.print("{}\n", .{distance});

}

fn roygbv_to_weight(c: u8) i32 {
    return switch (c) {
        'o' => 1,
        'y' => 2,
        'g' => 3,
        'b' => 4,
        'v' => 5,
        'r' => @as(i32,6),
        else => unreachable,
    };
}

fn problem_two(input: []const u8, allocator: std.mem.Allocator) !void {

    const input_sorted = try allocator.alloc(u8, input.len);
    @memcpy(input_sorted, input);

    std.mem.sort(u8, input_sorted, {}, struct {
        pub fn inner(_: void, a: u8, b: u8) bool {
            return roygbv_to_weight(a) > roygbv_to_weight(b);
        }
    }.inner);

    //std.debug.print("{s}\n", .{input_sorted});
    try problem_one(input_sorted);
}
