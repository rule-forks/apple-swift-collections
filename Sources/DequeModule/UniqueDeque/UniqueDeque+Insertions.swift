// ===----------------------------------------------------------------------===//
//
// This source file is part of the Swift Collections open source project
//
// Copyright (c) 2025 - 2026 Apple Inc. and the Swift project authors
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

extension UniqueDeque where Element: ~Copyable {
    @_alwaysEmitIntoClient
    @_transparent
    @discardableResult
    public mutating func insert(_ item: consuming Element, at index: Int) -> Int {
        _storage._checkValidIndex(index)
        _ensureFreeCapacity(1)
        return _storage._handle.uncheckedInsert(item, at: index)
    }
}

extension UniqueDeque where Element: ~Copyable {
    @_alwaysEmitIntoClient
    @inline(__always)
    @discardableResult
    public mutating func insert<E: Swift.Error>(
        addingCount newItemCount: Int,
        at index: Int,
        initializingWith initializer: (inout OutputSpan<Element>) throws(E) -> Void
    ) throws(E) -> Range<Int> {
        _storage._checkValidIndex(index)
        precondition(newItemCount >= 0, "Cannot add a negative number of items")
        guard newItemCount > 0 else { return index..<index }
        _ensureFreeCapacity(newItemCount)
        return try _storage._handle.uncheckedInsert(
            addingCount: newItemCount,
            at: index,
            initializingWith: initializer
        )
    }
}

extension UniqueDeque where Element: ~Copyable {
    @_alwaysEmitIntoClient
    @discardableResult
    @unsafe
    public mutating func insert(
        moving items: UnsafeMutableBufferPointer<Element>,
        at index: Int
    ) -> Range<Int> {
        guard !items.isEmpty else { return index..<index }
        var remainder = unsafe items
        let range = insert(addingCount: items.count, at: index) { target in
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
        public mutating func insert(
            moving items: inout InputSpan<Element>,
            at index: Int
        ) -> Range<Int> {
            unsafe items.withUnsafeMutableBufferPointer { buffer, count in
                let source = unsafe buffer._extracting(last: count)
                count = 0
                return unsafe self.insert(moving: source, at: index)
            }
        }
    #endif

    @_alwaysEmitIntoClient
    @discardableResult
    public mutating func insert(
        moving items: inout OutputSpan<Element>,
        at index: Int
    ) -> Range<Int> {
        unsafe items.withUnsafeMutableBufferPointer { buffer, count in
            let source = unsafe buffer._extracting(first: count)
            count = 0
            return unsafe self.insert(moving: source, at: index)
        }
    }
}

extension UniqueDeque {
    @_alwaysEmitIntoClient
    @discardableResult
    @unsafe
    public mutating func insert(
        copying items: UnsafeBufferPointer<Element>,
        at index: Int
    ) -> Range<Int> {
        guard items.count > 0 else { return index..<index }
        var remainder = unsafe items
        let range = insert(addingCount: remainder.count, at: index) { target in
            unsafe target.withUnsafeMutableBufferPointer { buffer, count in
                unsafe buffer.initializeAll(
                    fromContentsOf: remainder._extracting(first: buffer.count)
                )
                unsafe remainder = remainder._extracting(droppingFirst: buffer.count)
                count = buffer.count
            }
        }
        assert(remainder.isEmpty)
        return range
    }

    @_alwaysEmitIntoClient
    @discardableResult
    @unsafe
    public mutating func insert(
        copying items: UnsafeMutableBufferPointer<Element>,
        at index: Int
    ) -> Range<Int> {
        unsafe self.insert(copying: UnsafeBufferPointer(items), at: index)
    }

    @_alwaysEmitIntoClient
    @discardableResult
    public mutating func insert(
        copying items: Span<Element>,
        at index: Int
    ) -> Range<Int> {
        items.withUnsafeBufferPointer {
            unsafe self.insert(copying: $0, at: index)
        }
    }

    @_alwaysEmitIntoClient
    package mutating func _insertCollection(
        at index: Int,
        copying items: some Swift.Collection<Element>,
        newCount: Int
    ) -> Range<Int> {
        let done: Range<Int>? = items.withContiguousStorageIfAvailable { src in
            unsafe self.insert(copying: src, at: index)
        }
        if let done { return done }

        var i = items.startIndex
        let range = self.insert(addingCount: newCount, at: index) { target in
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
    public mutating func insert(
        copying items: some Swift.Collection<Element>,
        at index: Int
    ) -> Range<Int> {
        _insertCollection(
            at: index,
            copying: items,
            newCount: items.count
        )
    }
}
