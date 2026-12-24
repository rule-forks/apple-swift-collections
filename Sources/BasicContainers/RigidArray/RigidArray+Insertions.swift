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
    public mutating func insert(_ item: consuming Element, at index: Int) -> Int {
        _checkValidIndex(index)
        precondition(!isFull, "RigidArray capacity overflow")
        _ = _buffer.insert(item, at: Self._slot(index))
        return index
    }
}

extension RigidArray where Element: ~Copyable {
    @_alwaysEmitIntoClient
    @inline(__always)
    @discardableResult
    public mutating func insert<E: Swift.Error>(
        addingCount newItemCount: Int,
        at index: Int,
        initializingWith initializer: (inout OutputSpan<Element>) throws(E) -> Void
    ) throws(E) -> Range<Int> {
        _checkValidIndex(index)
        precondition(newItemCount >= 0, "Cannot add a negative number of items")
        precondition(newItemCount <= freeCapacity, "RigidArray capacity overflow")
        return try _uncheckedReplaceSubrange(
            index..<index,
            addingCount: newItemCount,
            initializingWith: initializer
        )
    }
}

extension RigidArray where Element: ~Copyable {
    @_alwaysEmitIntoClient
    @discardableResult
    public mutating func insert(
        moving items: UnsafeMutableBufferPointer<Element>,
        at index: Int
    ) -> Range<Int> {
        insert(addingCount: items.count, at: index) { target in
            unsafe target._append(moving: items)
        }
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

    @_alwaysEmitIntoClient
    @discardableResult
    public mutating func insert(
        moving items: inout RigidArray<Element>,
        at index: Int
    ) -> Range<Int> {
        guard !items.isEmpty else {
            _checkValidIndex(index)
            return index..<index
        }
        return items.edit { source in
            self.insert(moving: &source, at: index)
        }
    }
}

extension RigidArray {
    @inlinable
    @discardableResult
    public mutating func insert(
        copying newElements: UnsafeBufferPointer<Element>,
        at index: Int
    ) -> Range<Int> {
        guard newElements.count > 0 else {
            _checkValidIndex(index)
            return index..<index
        }
        return self.insert(addingCount: newElements.count, at: index) { target in
            unsafe target._append(copying: newElements)
        }
    }

    @inlinable
    @inline(__always)
    @discardableResult
    public mutating func insert(
        copying newElements: UnsafeMutableBufferPointer<Element>,
        at index: Int
    ) -> Range<Int> {
        unsafe self.insert(copying: UnsafeBufferPointer(newElements), at: index)
    }

    @inlinable
    @inline(__always)
    @discardableResult
    public mutating func insert(
        copying newElements: Span<Element>,
        at index: Int
    ) -> Range<Int> {
        guard newElements.count > 0 else {
            _checkValidIndex(index)
            return index..<index
        }
        return self.insert(addingCount: newElements.count, at: index) { target in
            target._append(copying: newElements)
        }
    }

    @_alwaysEmitIntoClient
    @discardableResult
    package mutating func _insertCollection(
        addingCount newCount: Int,
        copying items: some Swift.Collection<Element>,
        at index: Index
    ) -> Range<Int> {
        let res: Range<Int>? = items.withContiguousStorageIfAvailable { buffer in
            precondition(buffer.count == newCount, "Broken Collection: mismatching count")
            return self.insert(addingCount: buffer.count, at: index) { target in
                unsafe target._append(copying: buffer)
            }
        }
        if let res { return res }
        var it = items.makeIterator()
        self.insert(addingCount: newCount, at: index) { target in
            while !target.isFull {
                guard let item = it.next() else { preconditionFailure() }
                target.append(item)
            }
        }
        precondition(it.next() == nil, "Broken Collection")
        return index..<(index + newCount)
    }

    @_alwaysEmitIntoClient
    @inline(__always)
    @discardableResult
    public mutating func insert(
        copying items: some Swift.Collection<Element>,
        at index: Int
    ) -> Range<Int> {
        _insertCollection(addingCount: items.count, copying: items, at: index)
    }
}
