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

    try problem_one(input);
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

    //const pattern = "roygbv";

    var distance: i32 = 0;
    var head_pos: i32 = 0;
    //var shift: i32 = 0;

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

    std.debug.print("========================= ANSWER ONE ==========================\n", .{});
    //for (top_three[0..3]) |idcount| {
    //    std.debug.print("{s}, {}\n", idcount);
    //}

    std.debug.print("{}\n", .{distance});

    //const parseInt = std.fmt.parseInt;

    //return try parseInt(i32, top_three[0].id, 10) * try parseInt(i32, top_three[1].id, 10) * try parseInt(i32, top_three[2].id, 10);
}
