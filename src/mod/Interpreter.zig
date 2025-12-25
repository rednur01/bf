const std = @import("std");
const Parser = @import("Parser.zig");

const Interpreter = @This();

// TODO: Make this configurable
const tape_bytes = 30_000;

tape: [tape_bytes]i32 = [_]i32{0} ** tape_bytes,
pointer: usize = 0,

pub fn eval(self: *Interpreter, ast_nodes: []Parser.AST_Node) void {
    for (ast_nodes) |node| {
        switch (node.nodeType) {
            .ChangePointer => {
                if (node.val < 0 and self.pointer == 0) continue;
                if (node.val < 0) self.pointer -= @intCast(@abs(node.val));
                if (node.val > 0) self.pointer += @intCast(@abs(node.val));
            },
            .ChangeMemory => self.tape[self.pointer] += node.val,
            .Output => std.debug.print("{c}", .{@as(u8, @intCast(self.tape[self.pointer]))}),
            .Loop => {
                // TODO: Remove the null check once semantic analysis is ready
                if (node.children == null) {
                    @branchHint(.cold);
                    continue;
                }

                while (self.tape[self.pointer] != 0) {
                    self.eval(node.children.?);
                }
            },
            else => continue,
        }
    }
}
