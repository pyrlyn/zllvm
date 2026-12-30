const std = @import("std");
const c = @import("llvm_c");

/// Spells out the address of every array element as integer arithmetic, for LLVM's fast instruction selector.
///
/// AArch64's FastISel turns each variable index of a `getelementptr` into a constant, a multiplication and an
/// addition, even for elements of 4 bytes, and never folds it into the load or store (`selectGetElementPtr` and
/// `computeAddress` in AArch64FastISel.cpp). It does fold additions, shifts and extensions. So `p[i]` becomes
/// `inttoptr(ptrtoint(p) + (i << 2))`, which it selects as `ldr w8, [x9, w10, sxtw #2]`.
///
/// Addresses with constant indices only are left alone: those it folds.
pub fn expand(module: c.LLVMModuleRef, layout: c.LLVMTargetDataRef) void {
    const context = c.LLVMGetModuleContext(module);
    const builder = c.LLVMCreateBuilderInContext(context);
    defer c.LLVMDisposeBuilder(builder);
    const int = c.LLVMInt64TypeInContext(context);
    var function = c.LLVMGetFirstFunction(module);
    while (function != null) : (function = c.LLVMGetNextFunction(function)) {
        var block = c.LLVMGetFirstBasicBlock(function);
        while (block != null) : (block = c.LLVMGetNextBasicBlock(block)) {
            var next = c.LLVMGetFirstInstruction(block);
            while (next) |instruction| {
                next = c.LLVMGetNextInstruction(instruction);
                switch (c.LLVMGetInstructionOpcode(instruction)) {
                    c.LLVMGetElementPtr => expandOne(builder, layout, int, instruction),
                    c.LLVMPtrToInt => hideAddress(builder, instruction),
                    else => {},
                }
            }
        }
    }
}

/// Keeps FastISel from looking through a conversion that the module itself contains.
///
/// `computeAddress` has one place for the base of an address. In `x + (uintptr_t)&local` it stores `x` there and then the
/// stack slot, without a check, and the program reads the wrong address. `llc -O0 -fast-isel` of LLVM 23.1.8 does this
/// too. A stack variable gets into an addition only through this instruction.
fn hideAddress(builder: c.LLVMBuilderRef, conversion: c.LLVMValueRef) void {
    if (c.LLVMGetFirstUse(conversion) == null) return;
    c.LLVMPositionBuilderBefore(builder, c.LLVMGetNextInstruction(conversion));
    c.LLVMSetCurrentDebugLocation2(builder, c.LLVMInstructionGetDebugLoc(conversion));
    // Replacing first keeps the new instruction's own operand out of it.
    const placeholder = c.LLVMGetUndef(c.LLVMTypeOf(conversion));
    const hidden = c.LLVMBuildFreeze(builder, placeholder, "");
    c.LLVMReplaceAllUsesWith(conversion, hidden);
    _ = c.LLVMSetOperand(hidden, 0, conversion);
}

fn expandOne(builder: c.LLVMBuilderRef, layout: c.LLVMTargetDataRef, int: c.LLVMTypeRef, gep: c.LLVMValueRef) void {
    if (!canExpand(gep)) return;
    // Also takes over the debug location.
    c.LLVMPositionBuilderBefore(builder, gep);
    var address = c.LLVMBuildPtrToInt(builder, c.LLVMGetOperand(gep, 0), int, "");
    // FastISel folds only one index. Given two, it gives up on both, so an address that may already have one is hidden.
    var hide = isComputed(c.LLVMGetOperand(gep, 0));
    var offset: u64 = 0; // modulo 2^64, as the address
    var stepped = c.LLVMGetGEPSourceElementType(gep);
    for (1..@intCast(c.LLVMGetNumOperands(gep))) |i| {
        const index = c.LLVMGetOperand(gep, @intCast(i));
        if (i > 1) {
            if (c.LLVMGetTypeKind(stepped) == c.LLVMStructTypeKind) {
                const field: c_uint = @intCast(c.LLVMConstIntGetZExtValue(index));
                offset +%= c.LLVMOffsetOfElement(layout, stepped, field);
                stepped = c.LLVMStructGetTypeAtIndex(stepped, field);
                continue;
            }
            stepped = c.LLVMGetElementType(stepped);
        }
        const size = c.LLVMABISizeOfType(layout, stepped);
        if (c.LLVMIsAConstantInt(index) != null) {
            offset +%= @as(u64, @bitCast(c.LLVMConstIntGetSExtValue(index))) *% size;
            continue;
        }
        if (size == 0) continue;
        const wide = c.LLVMBuildIntCast2(builder, index, int, 1, ""); // sign-extends or truncates, as the index does
        if (hide) address = c.LLVMBuildFreeze(builder, address, "");
        hide = true;
        // The address stays on the left: FastISel loses the other operand when a stack variable is on the right.
        address = addScaled(builder, int, address, wide, size);
    }
    if (offset != 0) address = c.LLVMBuildAdd(builder, address, c.LLVMConstInt(int, offset, 0), "");
    c.LLVMReplaceAllUsesWith(gep, c.LLVMBuildIntToPtr(builder, address, c.LLVMTypeOf(gep), ""));
    c.LLVMInstructionEraseFromParent(gep);
}

/// `address + index * size`. FastISel folds a shift into an addition or a subtraction, but does not know the
/// multiply-add instructions. So where the odd part of the size is one more or one less than a power of two, as for most
/// structures and rows, a shifted addition or subtraction takes the place of a constant and a multiplication.
fn addScaled(builder: c.LLVMBuilderRef, int: c.LLVMTypeRef, address: c.LLVMValueRef, index: c.LLVMValueRef, size: u64) c.LLVMValueRef {
    const shift = @ctz(size);
    const odd = size >> @intCast(shift);
    if (odd == 1) return c.LLVMBuildAdd(builder, address, shl(builder, int, index, shift), "");
    if (std.math.isPowerOfTwo(odd - 1)) {
        const multiple = c.LLVMBuildAdd(builder, index, shl(builder, int, index, @ctz(odd - 1)), "");
        return c.LLVMBuildAdd(builder, address, shl(builder, int, multiple, shift), "");
    }
    if (std.math.isPowerOfTwo(odd +% 1)) {
        const negative = c.LLVMBuildSub(builder, index, shl(builder, int, index, @ctz(odd + 1)), "");
        return c.LLVMBuildSub(builder, address, shl(builder, int, negative, shift), "");
    }
    return c.LLVMBuildAdd(builder, address, c.LLVMBuildMul(builder, index, c.LLVMConstInt(int, size, 0), ""), "");
}

fn shl(builder: c.LLVMBuilderRef, int: c.LLVMTypeRef, value: c.LLVMValueRef, amount: u64) c.LLVMValueRef {
    return if (amount == 0) value else c.LLVMBuildShl(builder, value, c.LLVMConstInt(int, amount, 0), "");
}

/// Whether FastISel would look through the instruction for more parts of the address.
fn isComputed(pointer: c.LLVMValueRef) bool {
    if (c.LLVMIsAInstruction(pointer) == null) return false;
    return switch (c.LLVMGetInstructionOpcode(pointer)) {
        c.LLVMGetElementPtr, c.LLVMIntToPtr, c.LLVMBitCast => true,
        else => false,
    };
}

/// A single address in the default address space with a variable index, through types of a fixed size.
fn canExpand(gep: c.LLVMValueRef) bool {
    const pointer = c.LLVMTypeOf(gep);
    if (c.LLVMGetTypeKind(pointer) != c.LLVMPointerTypeKind or c.LLVMGetPointerAddressSpace(pointer) != 0) return false;
    var variable = false;
    var stepped = c.LLVMGetGEPSourceElementType(gep);
    if (!hasFixedSize(stepped)) return false;
    for (1..@intCast(c.LLVMGetNumOperands(gep))) |i| {
        const index = c.LLVMGetOperand(gep, @intCast(i));
        // An index wider than 64 bits has no accessor for its value.
        if (c.LLVMGetTypeKind(c.LLVMTypeOf(index)) != c.LLVMIntegerTypeKind or c.LLVMGetIntTypeWidth(c.LLVMTypeOf(index)) > 64) return false;
        if (c.LLVMIsAConstantInt(index) == null) {
            if (c.LLVMIsConstant(index) != 0) return false; // undefined, or a constant expression
            variable = true;
        }
        if (i == 1) continue;
        stepped = switch (c.LLVMGetTypeKind(stepped)) {
            c.LLVMStructTypeKind => c.LLVMStructGetTypeAtIndex(stepped, @intCast(c.LLVMConstIntGetZExtValue(index))),
            c.LLVMArrayTypeKind => c.LLVMGetElementType(stepped),
            else => return false, // the elements of a vector are packed by their own rule
        };
    }
    return variable;
}

/// Scalable vectors, and arrays and structures of them, have no size at compile time. All fields of such a structure
/// have the same type.
fn hasFixedSize(outer: c.LLVMTypeRef) bool {
    var ty = outer;
    while (true) switch (c.LLVMGetTypeKind(ty)) {
        c.LLVMArrayTypeKind => ty = c.LLVMGetElementType(ty),
        c.LLVMStructTypeKind => ty = if (c.LLVMCountStructElementTypes(ty) == 0) return true else c.LLVMStructGetTypeAtIndex(ty, 0),
        c.LLVMScalableVectorTypeKind, c.LLVMTargetExtTypeKind => return false,
        else => return true,
    };
}
