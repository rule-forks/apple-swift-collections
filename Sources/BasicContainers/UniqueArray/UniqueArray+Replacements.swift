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

#if !COLLECTIONS_SINGLE_MODULE
    import InternalCollectionsUtilities
    import SpanPreview
#endif

@available(SwiftStdlib 5.0, *)
extension UniqueArray where Element: ~Copyable {
    @_alwaysEmitIntoClient
    @discardableResult
    public mutating func replaceSubrange<E: Swift.Error>(
        _ subrange: Range<Int>,
        addingCount newItemCount: Int,
        initializingWith initializer: (inout OutputSpan<Element>) throws(E) -> Void
    ) throws(E) -> Range<Int> {
        _storage._checkValidBounds(subrange)
        precondition(newItemCount >= 0, "Cannot add a negative number of items")
        _ensureFreeCapacity(newItemCount - subrange.count)
        return try _storage._uncheckedReplaceSubrange(
            subrange,
            addingCount: newItemCount,
            initializingWith: initializer
        )
    }
}

@available(SwiftStdlib 5.0, *)
extension UniqueArray where Element: ~Copyable {
    #if UnstableContainersPreview
        @_alwaysEmitIntoClient
        @discardableResult
        public mutating func replaceSubrange<E: Swift.Error>(
            _ subrange: Range<Int>,
            consumingWith consumer: (inout InputSpan<Element>) -> Void,
            addingCount newItemCount: Int,
            initializingWith initializer: (inout OutputSpan<Element>) throws(E) -> Void
        ) throws(E) -> Range<Int> {
            _storage._checkValidBounds(subrange)
            precondition(newItemCount >= 0, "Cannot add a negative number of items")
            _ensureFreeCapacity(newItemCount - subrange.count)
            return try _storage._uncheckedReplaceSubrange(
                subrange,
                consumingWith: consumer,
                addingCount: newItemCount,
                initializingWith: initializer
            )
        }
    #endif
}

@available(SwiftStdlib 5.0, *)
extension UniqueArray where Element: ~Copyable {
    @_alwaysEmitIntoClient
    @discardableResult
    @unsafe
    public mutating func replaceSubrange(
        _ subrange: Range<Int>,
        moving newElements: UnsafeMutableBufferPointer<Element>,
    ) -> Range<Int> {
        _ensureFreeCapacity(newElements.count - subrange.count)
        return unsafe _storage.replaceSubrange(subrange, moving: newElements)
    }

    #if UnstableContainersPreview
        @_alwaysEmitIntoClient
        @discardableResult
        public mutating func replaceSubrange(
            _ subrange: Range<Int>,
            moving items: inout InputSpan<Element>
        ) -> Range<Int> {
            _ensureFreeCapacity(items.count - subrange.count)
            return _storage.replaceSubrange(subrange, moving: &items)
        }
    #endif

    @_alwaysEmitIntoClient
    @discardableResult
    public mutating func replaceSubrange(
        _ subrange: Range<Int>,
        moving items: inout OutputSpan<Element>
    ) -> Range<Int> {
        _ensureFreeCapacity(items.count - subrange.count)
        return _storage.replaceSubrange(subrange, moving: &items)
    }

    @_alwaysEmitIntoClient
    @discardableResult
    public mutating func replaceSubrange(
        _ subrange: Range<Int>,
        moving newElements: inout RigidArray<Element>,
    ) -> Range<Int> {
        _ensureFreeCapacity(newElements.count - subrange.count)
        return _storage.replaceSubrange(subrange, moving: &newElements)
    }
}

@available(SwiftStdlib 5.0, *)
extension UniqueArray where Element: ~Copyable {
    @_alwaysEmitIntoClient
    @discardableResult
    public mutating func replaceSubrange(
        _ subrange: Range<Int>,
        consuming newElements: consuming RigidArray<Element>,
    ) -> Range<Int> {
        replaceSubrange(subrange, moving: &newElements)
    }
}

@available(SwiftStdlib 5.0, *)
extension UniqueArray {
    @_alwaysEmitIntoClient
    @inline(__always)
    @discardableResult
    @unsafe
    public mutating func replaceSubrange(
        _ subrange: Range<Int>,
        copying newElements: UnsafeBufferPointer<Element>
    ) -> Range<Int> {
        _ensureFreeCapacity(newElements.count - subrange.count)
        return unsafe _storage.replaceSubrange(subrange, copying: newElements)
    }

    @_alwaysEmitIntoClient
    @inline(__always)
    public mutating func replaceSubrange(
        _ subrange: Range<Int>,
        copying newElements: UnsafeMutableBufferPointer<Element>
    ) {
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
        _ensureFreeCapacity(newElements.count - subrange.count)
        return _storage.replaceSubrange(subrange, copying: newElements)
    }

    @_alwaysEmitIntoClient
    @inline(__always)
    @discardableResult
    public mutating func replaceSubrange(
        _ subrange: Range<Int>,
        copying newElements: __owned some Swift.Collection<Element>
    ) -> Range<Int> {
        let c = newElements.count
        _ensureFreeCapacity(c - subrange.count)
        return _storage._replaceSubrange(
            subrange,
            copyingCollection: newElements,
            newCount: c
        )
    }
}
