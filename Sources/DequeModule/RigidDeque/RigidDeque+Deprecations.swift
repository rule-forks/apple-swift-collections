// ===----------------------------------------------------------------------===//
//
// This source file is part of the Swift Collections open source project
//
// Copyright (c) 2026 Apple Inc. and the Swift project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
//
// See https://swift.org/LICENSE.txt for license information
//
// SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
//
// ===----------------------------------------------------------------------===//

// Changed by rule-forks from the original. The changes are in the history of this repository.

extension RigidDeque where Element: ~Copyable {
    @available(*, deprecated, renamed: "setCapacity(_:)")
    @_alwaysEmitIntoClient
    public mutating func reallocate(capacity newCapacity: Int) {
        _handle.reallocate(capacity: newCapacity)
    }

    @available(*, deprecated, renamed: "replaceSubrange(_:addingCount:initializingWith:)")
    @inlinable
    public mutating func replace<E: Error>(
        removing subrange: Range<Int>,
        addingCount newItemCount: Int,
        initializingWith initializer: (inout OutputSpan<Element>) throws(E) -> Void
    ) throws(E) {
        try replaceSubrange(
            subrange,
            addingCount: newItemCount,
            initializingWith: initializer
        )
    }

    @available(*, deprecated, renamed: "replaceSubrange(_:moving:)")
    @_alwaysEmitIntoClient
    @unsafe
    public mutating func replace(
        removing subrange: Range<Int>,
        moving items: UnsafeMutableBufferPointer<Element>,
    ) {
        unsafe replaceSubrange(subrange, moving: items)
    }

    @available(*, deprecated, renamed: "replaceSubrange(_:moving:)")
    @_alwaysEmitIntoClient
    public mutating func replace(
        removing subrange: Range<Int>,
        moving items: inout OutputSpan<Element>
    ) {
        self.replaceSubrange(subrange, moving: &items)
    }
}

extension RigidDeque {
    @available(*, deprecated, renamed: "replaceSubrange(_:copying:)")
    @inlinable
    @unsafe
    public mutating func replace(
        removing subrange: Range<Int>,
        copying items: UnsafeBufferPointer<Element>
    ) {
        unsafe replaceSubrange(subrange, copying: items)
    }

    @available(*, deprecated, renamed: "replaceSubrange(_:copying:)")
    @inlinable
    @unsafe
    public mutating func replace(
        removing subrange: Range<Int>,
        copying items: UnsafeMutableBufferPointer<Element>
    ) {
        unsafe replaceSubrange(subrange, copying: items)
    }

    @available(*, deprecated, renamed: "replaceSubrange(_:copying:)")
    @inlinable
    public mutating func replace(
        removing subrange: Range<Int>,
        copying items: Span<Element>
    ) {
        replaceSubrange(subrange, copying: items)
    }

    @available(*, deprecated, renamed: "replaceSubrange(_:copying:)")
    @inlinable
    @inline(__always)
    public mutating func replace(
        removing subrange: Range<Int>,
        copying items: __owned some Collection<Element>
    ) {
        replaceSubrange(subrange, copying: items)
    }
}
