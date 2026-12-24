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

extension RigidDeque where Element: ~Copyable {
    @_alwaysEmitIntoClient
    @_transparent
    public mutating func prepend(_ item: consuming Element) {
        precondition(!isFull, "RigidDeque capacity overflow")
        _handle.uncheckedPrepend(item)
    }

    @_alwaysEmitIntoClient
    @_transparent
    public mutating func pushFirst(_ item: consuming Element) -> Element? {
        if isFull { return item }
        prepend(item)
        return nil
    }
}

extension RigidDeque where Element: ~Copyable {
    @_alwaysEmitIntoClient
    @discardableResult
    public mutating func prepend<E: Swift.Error>(
        addingCount newItemCount: Int,
        initializingWith body: (inout OutputSpan<Element>) throws(E) -> Void
    ) throws(E) -> Range<Int> {
        precondition(newItemCount >= 0, "Cannot prepend a negative number of items")
        guard newItemCount > 0 else { return 0..<0 }
        precondition(freeCapacity >= newItemCount, "RigidDeque capacity overflow")
        return try _handle.uncheckedPrepend(
            addingCount: newItemCount,
            initializingWith: body
        )
    }
}

extension RigidDeque where Element: ~Copyable {
    @_alwaysEmitIntoClient
    @inline(__always)
    @discardableResult
    @unsafe
    public mutating func prepend(
        moving items: UnsafeMutableBufferPointer<Element>
    ) -> Range<Int> {
        precondition(items.count <= freeCapacity, "RigidDeque capacity overflow")
        return unsafe _handle.uncheckedPrepend(moving: items)
    }

    #if UnstableContainersPreview
        @_alwaysEmitIntoClient
        @discardableResult
        public mutating func prepend(
            moving items: inout InputSpan<Element>
        ) -> Range<Int> {
            unsafe items.withUnsafeMutableBufferPointer { buffer, count in
                let source = unsafe buffer._extracting(last: count)
                count = 0
                return unsafe self.prepend(moving: source)
            }
        }
    #endif

    @_alwaysEmitIntoClient
    @discardableResult
    public mutating func prepend(
        moving items: inout OutputSpan<Element>
    ) -> Range<Int> {
        unsafe items.withUnsafeMutableBufferPointer { buffer, count in
            let source = unsafe buffer._extracting(first: count)
            count = 0
            return unsafe self.prepend(moving: source)
        }
    }
}

extension RigidDeque {
    @inlinable
    @_alwaysEmitIntoClient
    @discardableResult
    @unsafe
    public mutating func prepend(
        copying items: UnsafeBufferPointer<Element>
    ) -> Range<Int> {
        precondition(
            items.count <= freeCapacity,
            "RigidDeque capacity overflow"
        )
        return unsafe _handle.uncheckedPrepend(copying: items)
    }

    @inlinable
    @_alwaysEmitIntoClient
    @discardableResult
    @unsafe
    public mutating func prepend(
        copying items: UnsafeMutableBufferPointer<Element>
    ) -> Range<Int> {
        unsafe self.prepend(copying: UnsafeBufferPointer(items))
    }

    @inlinable
    @_alwaysEmitIntoClient
    @discardableResult
    public mutating func prepend(copying items: Span<Element>) -> Range<Int> {
        items.withUnsafeBufferPointer { source in
            unsafe self.prepend(copying: source)
        }
    }

    @inlinable
    internal mutating func _prepend<
        S: Iterable & ~Copyable & ~Escapable
    >(
        copying items: borrowing S
    ) throws(S.Failure)
    where S.Element == Element {
        let oldCount = self.count
        defer { _handle.rotate(toStartAtOffset: oldCount) }
        try self._append(copying: items)
    }

    @inlinable
    package mutating func _prepend<
        S: Iterable & ~Copyable & ~Escapable
    >(
        copying items: borrowing S,
        exactCount: Int
    ) throws(S.Failure) -> Range<Int>
    where S.Element == Element {
        var it = items.makeBorrowingIterator()
        return try self.prepend(addingCount: exactCount) { target throws(S.Failure) in
            while !target.isFull {
                let span = try it.nextSpan(maxCount: target.freeCapacity)
                if span.isEmpty { break }
                target._append(copying: span)
            }
        }
    }

    @_alwaysEmitIntoClient
    public mutating func prepend<S: Iterable & ~Copyable & ~Escapable>(
        copying items: borrowing S
    ) throws(S.Failure)
    where S.Element == Element {
        try self._prepend(copying: items)
    }

    @inlinable
    @_alwaysEmitIntoClient
    public mutating func prepend(
        copying items: some Swift.Sequence<Element>
    ) {
        let done: Void? = items.withContiguousStorageIfAvailable { source in
            unsafe self.prepend(copying: source)
            return
        }
        guard done == nil else { return }
        let oldCount = self.count
        self.append(copying: items)
        _handle.rotate(toStartAtOffset: oldCount)
    }

    @inlinable
    @_alwaysEmitIntoClient
    @discardableResult
    public mutating func prepend(
        copying items: some Swift.Collection<Element>
    ) -> Range<Int> {
        let res: Range<Int>? = items.withContiguousStorageIfAvailable { source in
            return unsafe self.prepend(copying: source)
        }
        if let res { return res }
        let c = items.count
        guard c > 0 else { return 0..<0 }
        precondition(c <= freeCapacity, "RigidDeque capacity overflow")
        return _handle.uncheckedPrepend(copying: items, exactCount: c)
    }

    @_alwaysEmitIntoClient
    public mutating func prepend<S: Iterable & Swift.Sequence<Element>>(
        copying items: borrowing S
    ) throws(S.Failure)
    where S.Element == Element {
        try self._prepend(copying: items)
    }

    @_alwaysEmitIntoClient
    @discardableResult
    public mutating func prepend<S: Iterable & Swift.Collection<Element>>(
        copying items: borrowing S
    ) throws(S.Failure) -> Range<Int>
    where S.Element == Element {
        try self._prepend(copying: items, exactCount: items.count)
    }
}
