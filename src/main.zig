const std = @import("std");
const lex = @import("mod/Lexer.zig").lex;
const Parser = @import("mod/Parser.zig");
const Interpreter = @import("mod/Interpreter.zig");

pub fn main() !void {
    const allocator = std.heap.smp_allocator;

    var threaded = std.Io.Threaded.init(allocator);
    defer threaded.deinit();

    const io = threaded.io();

    // FIXME: Read from args
    const source_path = "examples/squareNumbers.bf";

    const file = try std.Io.Dir.cwd().openFile(io, source_path, .{ .mode = .read_only });
    defer file.close(io);

    const stat = try file.stat(io);
    const file_size = stat.size;

    // FIXME: Feels a bit strange to instantiate the reader with
    // a buffer but then needing an allocator to read
    // What's the correct pattern in 0.16?
    // Docs seem to say readSliceAll()

    var file_buffer: [1024 * 4]u8 = undefined;
    var file_reader = file.reader(io, &file_buffer);

    const source_code = try file_reader.interface.readAlloc(allocator, file_size);

    // Interpret
    // TODO: Encapsulate

    const tokens = try lex(allocator, source_code);

    var parser: Parser = .init;
    const ast = try parser.parse(allocator, tokens);

    // TODO: Semantic analysis

    var interpreter: Interpreter = .{};
    interpreter.eval(ast);

    std.debug.print("\n", .{});
}
