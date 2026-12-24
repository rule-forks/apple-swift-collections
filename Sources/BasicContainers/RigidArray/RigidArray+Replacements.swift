// ===----------------------------------------------------------------------===//
//
// This source file is part of the Swift Collections open source project
//
// Copyright (c) 2024 - 2026 Apple Inc. and the Swift project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
//
// See https://swift.org/LICENSE.txt for license information
//
// SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
//
// ===----------------------------------------------------------------------===//

// Changed by rule-forks from the original. The changes are in the history of this repository.

import Buffer
import Buffer_Linear
import Cardinal
import Index
import InternalCollectionsUtilities
import Memory
import Ordinal
import SpanPreview
import Storage
import Tagged

extension RigidArray where Element: ~Copyable {
    @inlinable
    @discardableResult
    public mutating func replaceSubrange<E: Swift.Error>(
        _ subrange: Range<Int>,
        addingCount newItemCount: Int,
        initializingWith initializer: (inout OutputSpan<Element>) throws(E) -> Void
    ) throws(E) -> Range<Int> {
        _checkValidBounds(subrange)
        precondition(newItemCount >= 0, "Cannot add a negative number of items")
        precondition(
            newItemCount - subrange.count <= freeCapacity,
            "RigidArray capacity overflow"
        )
        return try _uncheckedReplaceSubrange(
            subrange,
            addingCount: newItemCount,
            initializingWith: initializer
        )
    }

    @_alwaysEmitIntoClient
    internal mutating func _uncheckedReplaceSubrange<E: Swift.Error>(
        _ subrange: Range<Int>,
        addingCount newItemCount: Int,
        initializingWith initializer: (inout OutputSpan<Element>) throws(E) -> Void
    ) throws(E) -> Range<Int> {
        let kept = count &- subrange.count
        try _buffer.replace(
            range: Self._slots(subrange),
            upTo: Self._total(newItemCount),
            initializingWith: initializer
        )
        return subrange.lowerBound..<(subrange.lowerBound + count - kept)
    }
}

extension RigidArray where Element: ~Copyable {
    #if UnstableContainersPreview
        @inlinable
        @discardableResult
        public mutating func replaceSubrange<E: Swift.Error>(
            _ subrange: Range<Int>,
            consumingWith consumer: (inout InputSpan<Element>) -> Void,
            addingCount newItemCount: Int,
            initializingWith initializer: (inout OutputSpan<Element>) throws(E) -> Void
        ) throws(E) -> Range<Int> {
            _checkValidBounds(subrange)
            precondition(newItemCount >= 0, "Cannot add a negative number of items")
            precondition(
                newItemCount - subrange.count <= freeCapacity,
                "RigidArray capacity overflow"
            )
            return try _uncheckedReplaceSubrange(
                subrange,
                consumingWith: consumer,
                addingCount: newItemCount,
                initializingWith: initializer
            )
        }

        @_alwaysEmitIntoClient
        internal mutating func _uncheckedReplaceSubrange<E: Swift.Error>(
            _ subrange: Range<Int>,
            consumingWith consumer: (inout InputSpan<Element>) -> Void,
            addingCount newItemCount: Int,
            initializingWith initializer: (inout OutputSpan<Element>) throws(E) -> Void
        ) throws(E) -> Range<Int> {
            if !subrange.isEmpty {
                consumeSubrange(subrange, consumingWith: consumer)
            }
            return try _uncheckedReplaceSubrange(
                subrange.lowerBound..<subrange.lowerBound,
                addingCount: newItemCount,
                initializingWith: initializer
            )
        }
    #endif
}

extension RigidArray where Element: ~Copyable {
    @_alwaysEmitIntoClient
    @discardableResult
    public mutating func replaceSubrange(
        _ subrange: Range<Int>,
        moving newElements: UnsafeMutableBufferPointer<Element>,
    ) -> Range<Int> {
        replaceSubrange(subrange, addingCount: newElements.count) { target in
            unsafe target.withUnsafeMutableBufferPointer { buffer, count in
                count = unsafe buffer._moveInitializePrefix(from: newElements)
            }
        }
    }

    #if UnstableContainersPreview
        @_alwaysEmitIntoClient
        @discardableResult
        public mutating func replaceSubrange(
            _ subrange: Range<Int>,
            moving items: inout InputSpan<Element>
        ) -> Range<Int> {
            unsafe items.withUnsafeMutableBufferPointer { buffer, count in
                let source = unsafe buffer._extracting(last: count)
                count = 0
                return unsafe self.replaceSubrange(subrange, moving: source)
            }
        }
    #endif

    @_alwaysEmitIntoClient
    @discardableResult
    public mutating func replaceSubrange(
        _ subrange: Range<Int>,
        moving items: inout OutputSpan<Element>
    ) -> Range<Int> {
        unsafe items.withUnsafeMutableBufferPointer { buffer, count in
            let source = unsafe buffer._extracting(first: count)
            count = 0
            return unsafe self.replaceSubrange(subrange, moving: source)
        }
    }

    @_alwaysEmitIntoClient
    @discardableResult
    public mutating func replaceSubrange(
        _ subrange: Range<Int>,
        moving newElements: inout RigidArray<Element>,
    ) -> Range<Int> {
        newElements.edit { source in
            self.replaceSubrange(subrange, moving: &source)
        }
    }
}

extension RigidArray where Element: ~Copyable {
    @_alwaysEmitIntoClient
    @discardableResult
    public mutating func replaceSubrange(
        _ subrange: Range<Int>,
        consuming newElements: consuming RigidArray<Element>,
    ) -> Range<Int> {
        replaceSubrange(subrange, moving: &newElements)
    }
}

extension RigidArray {
    @_alwaysEmitIntoClient
    @discardableResult
    public mutating func replaceSubrange(
        _ subrange: Range<Int>,
        copying newElements: UnsafeBufferPointer<Element>
    ) -> Range<Int> {
        replaceSubrange(subrange, addingCount: newElements.count) { target in
            unsafe target.withUnsafeMutableBufferPointer { buffer, count in
                count = unsafe buffer._initializePrefix(copying: newElements)
            }
        }
    }

    @_alwaysEmitIntoClient
    @discardableResult
    @unsafe
    public mutating func replaceSubrange(
        _ subrange: Range<Int>,
        copying newElements: UnsafeMutableBufferPointer<Element>
    ) -> Range<Int> {
        unsafe self.replaceSubrange(
            subrange,
            copying: UnsafeBufferPointer(newElements)
        )
    }

    @_alwaysEmitIntoClient
    @discardableResult
    public mutating func replaceSubrange(
        _ subrange: Range<Int>,
        copying newElements: Span<Element>
    ) -> Range<Int> {
        newElements.withUnsafeBufferPointer { buffer in
            unsafe self.replaceSubrange(subrange, copying: buffer)
        }
    }

    @inlinable
    internal mutating func _replaceSubrange(
        _ subrange: Range<Int>,
        copyingCollection newElements: __owned some Swift.Collection<Element>,
        newCount: Int
    ) -> Range<Int> {
        self.replaceSubrange(subrange, addingCount: newCount) { target in
            unsafe target.withUnsafeMutableBufferPointer { dst, dstCount in
                let done: Void? = newElements.withContiguousStorageIfAvailable { src in
                    let i = unsafe dst._initializePrefix(copying: src)
                    precondition(
                        i == newCount,
                        "Broken Collection: count doesn't match contents"
                    )
                    dstCount = i
                }
                if done != nil { return }

                var (it, copied) = unsafe newElements._copyContents(initializing: dst)
                dstCount = copied
                precondition(
                    it.next() == nil && copied == newCount,
                    "Broken Collection: count doesn't match contents"
                )
            }
        }

    }

    @_alwaysEmitIntoClient
    @inline(__always)
    @discardableResult
    public mutating func replaceSubrange(
        _ subrange: Range<Int>,
        copying newElements: __owned some Swift.Collection<Element>
    ) -> Range<Int> {
        _replaceSubrange(
            subrange,
            copyingCollection: newElements,
            newCount: newElements.count
        )
    }
}
