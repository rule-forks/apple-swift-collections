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

public import InternalCollectionsUtilities

#if UnstableContainersPreview
    public import SpanPreview
#endif

extension RigidDeque where Element: ~Copyable {
    @_alwaysEmitIntoClient
    @discardableResult
    public mutating func replaceSubrange<E: Swift.Error>(
        _ subrange: Range<Int>,
        addingCount newItemCount: Int,
        initializingWith initializer: (inout OutputSpan<Element>) throws(E) -> Void
    ) throws(E) -> Range<Int> {
        _checkValidBounds(subrange)
        precondition(newItemCount >= 0, "Cannot add a negative number of items")
        precondition(
            count - subrange.count + newItemCount <= capacity,
            "RigidDeque capacity overflow"
        )
        return try _handle.uncheckedReplaceSubrange(
            subrange,
            addingCount: newItemCount,
            initializingWith: initializer
        )
    }

    #if UnstableContainersPreview
        @_alwaysEmitIntoClient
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
                count - subrange.count + newItemCount <= capacity,
                "RigidDeque capacity overflow"
            )
            _handle.uncheckedConsume(offsets: subrange, with: consumer)
            return try _handle.uncheckedInsert(
                addingCount: newItemCount,
                at: subrange.lowerBound,
                initializingWith: initializer
            )
        }
    #endif
}

extension RigidDeque where Element: ~Copyable {
    @_alwaysEmitIntoClient
    @discardableResult
    @unsafe
    public mutating func replaceSubrange(
        _ subrange: Range<Int>,
        moving items: UnsafeMutableBufferPointer<Element>,
    ) -> Range<Int> {
        var remainder = unsafe items
        let range = replaceSubrange(subrange, addingCount: remainder.count) { target in
            unsafe target.withUnsafeMutableBufferPointer { buffer, count in
                unsafe buffer.moveInitializeAll(
                    fromContentsOf: remainder._trim(first: buffer.count)
                )
                count = buffer.count
            }
        }
        assert(remainder.isEmpty)
        return range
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
}

extension RigidDeque {
    @_alwaysEmitIntoClient
    @discardableResult
    @unsafe
    public mutating func replaceSubrange(
        _ subrange: Range<Int>,
        copying items: UnsafeBufferPointer<Element>
    ) -> Range<Int> {
        var remainder = unsafe items
        let range = replaceSubrange(subrange, addingCount: remainder.count) { target in
            unsafe target.withUnsafeMutableBufferPointer { dst, dstCount in
                unsafe dst.initializeAll(fromContentsOf: remainder._trim(first: dst.count))
                dstCount += dst.count
            }
        }
        assert(remainder.isEmpty)
        return range
    }

    @_alwaysEmitIntoClient
    @discardableResult
    @unsafe
    public mutating func replaceSubrange(
        _ subrange: Range<Int>,
        copying items: UnsafeMutableBufferPointer<Element>
    ) -> Range<Int> {
        unsafe self.replaceSubrange(subrange, copying: UnsafeBufferPointer(items))
    }

    @_alwaysEmitIntoClient
    @discardableResult
    public mutating func replaceSubrange(
        _ subrange: Range<Int>,
        copying items: Span<Element>
    ) -> Range<Int> {
        items.withUnsafeBufferPointer { buffer in
            unsafe self.replaceSubrange(subrange, copying: buffer)
        }
    }

    @_alwaysEmitIntoClient
    internal mutating func _replaceSubrange(
        _ subrange: Range<Int>,
        copyingCollection items: __owned some Swift.Collection<Element>,
        newCount: Int
    ) -> Range<Int> {
        let res: Range<Int>? = items.withContiguousStorageIfAvailable { src in
            precondition(
                src.count == newCount,
                "Broken Collection: count doesn't match contents"
            )
            return unsafe self.replaceSubrange(subrange, copying: src)
        }
        if let res { return res }

        var i = items.startIndex
        let range = self.replaceSubrange(subrange, addingCount: newCount) { target in
            while !target.isFull {
                target.append(items[i])
                items.formIndex(after: &i)
            }
        }
        precondition(
            i == items.endIndex,
            "Broken Collection: count doesn't match contents"
        )
        return range
    }

    @_alwaysEmitIntoClient
    @inline(__always)
    @discardableResult
    public mutating func replaceSubrange(
        _ subrange: Range<Int>,
        copying items: __owned some Swift.Collection<Element>
    ) -> Range<Int> {
        _replaceSubrange(subrange, copyingCollection: items, newCount: items.count)
    }
}
