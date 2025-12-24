const std = @import("std");
const Lexer = @import("Lexer.zig");

const Parser = @This();

token_idx: usize = 0,

pub const init: Parser = .{};

pub fn parse(self: *Parser, allocator: std.mem.Allocator, tokens: []Lexer.Token) ![]AST_Node {
    var ast = std.ArrayList(AST_Node).empty;

    while (self.token_idx < tokens.len) {
        const token = tokens[self.token_idx];
        self.token_idx += 1; // Consume token

        var node: ?AST_Node = null;

        // TODO: Cleanup the globbing logic a bit

        switch (token.tokenType) {
            .PointerIncrement => {
                if (ast.items.len > 0 and ast.items[ast.items.len - 1].nodeType == .ChangePointer) {
                    // Glob
                    ast.items[ast.items.len - 1].val += 1;
                } else {
                    node = .{ .nodeType = .ChangePointer, .val = 1 };
                }
            },
            .PointerDecrement => {
                if (ast.items.len > 0 and ast.items[ast.items.len - 1].nodeType == .ChangePointer) {
                    // Glob
                    ast.items[ast.items.len - 1].val -= 1;
                } else {
                    node = .{ .nodeType = .ChangePointer, .val = -1 };
                }
            },
            .MemoryIncrement => {
                if (ast.items.len > 0 and ast.items[ast.items.len - 1].nodeType == .ChangeMemory) {
                    // Glob
                    ast.items[ast.items.len - 1].val += 1;
                } else {
                    node = .{ .nodeType = .ChangeMemory, .val = 1 };
                }
            },
            .MemoryDecrement => {
                if (ast.items.len > 0 and ast.items[ast.items.len - 1].nodeType == .ChangeMemory) {
                    // Glob
                    ast.items[ast.items.len - 1].val -= 1;
                } else {
                    node = .{ .nodeType = .ChangeMemory, .val = -1 };
                }
            },
            .Output => node = .{ .nodeType = .Output },
            .Input => node = .{ .nodeType = .Input },
            .LoopStart => node = .{
                .nodeType = .Loop,
                .children = try self.parse(allocator, tokens),
            },
            .LoopEnd => break,
        }

        if (node != null) {
            try ast.append(allocator, node.?);
        }
    }

    return ast.toOwnedSlice(allocator);
}

pub const AST_NodeType = enum {
    ChangePointer,
    ChangeMemory,
    Output,
    Input,
    Loop,
};

pub const AST_Node = struct {
    nodeType: AST_NodeType,
    val: i32 = 0,
    children: ?[]AST_Node = null,
};
