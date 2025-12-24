const std = @import("std");

pub fn lex(allocator: std.mem.Allocator, source_code: []const u8) ![]Token {
    var tokens: std.ArrayList(Token) = .empty;

    for (source_code) |c| {
        const tokenType: TokenType = switch (c) {
            '>' => .PointerIncrement,
            '<' => .PointerDecrement,
            '+' => .MemoryIncrement,
            '-' => .MemoryDecrement,
            '.' => .Output,
            ',' => .Input,
            '[' => .LoopStart,
            ']' => .LoopEnd,
            else => continue,
        };

        try tokens.append(allocator, Token{ .tokenType = tokenType });
    }

    return tokens.toOwnedSlice(allocator);
}

pub const TokenType = enum {
    PointerIncrement,
    PointerDecrement,
    MemoryIncrement,
    MemoryDecrement,
    Output,
    Input,
    LoopStart,
    LoopEnd,
};

pub const Token = struct {
    tokenType: TokenType,
};
