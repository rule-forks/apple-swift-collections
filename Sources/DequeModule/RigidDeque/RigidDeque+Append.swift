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
    @inline(__always)
    public mutating func append(_ item: consuming Element) {
        precondition(!isFull, "RigidDeque capacity overflow")
        _handle.uncheckedAppend(item)
    }

    @_alwaysEmitIntoClient
    @inline(__always)
    public mutating func pushLast(_ item: consuming Element) -> Element? {
        if isFull { return item }
        append(item)
        return nil
    }
}

extension RigidDeque where Element: ~Copyable {
    @_alwaysEmitIntoClient
    @inline(__always)
    @discardableResult
    public mutating func append<E: Swift.Error>(
        addingCount newItemCount: Int,
        initializingWith body: (inout OutputSpan<Element>) throws(E) -> Void
    ) throws(E) -> Range<Int> {
        precondition(newItemCount >= 0, "Cannot append a negative number of items")
        guard newItemCount > 0 else {
            return unsafe Range(uncheckedBounds: (count, count))
        }
        precondition(freeCapacity >= newItemCount, "RigidDeque capacity overflow")
        return try _handle.uncheckedAppend(
            addingCount: newItemCount,
            initializingWith: body
        )
    }
}

extension RigidDeque where Element: ~Copyable {
    @_alwaysEmitIntoClient
    @discardableResult
    @unsafe
    public mutating func append(
        moving items: UnsafeMutableBufferPointer<Element>
    ) -> Range<Int> {
        precondition(items.count <= freeCapacity, "RigidDeque capacity overflow")
        return unsafe _handle.uncheckedAppend(moving: items)
    }

    #if UnstableContainersPreview
        @_alwaysEmitIntoClient
        @discardableResult
        public mutating func append(
            moving items: inout InputSpan<Element>
        ) -> Range<Int> {
            unsafe items.withUnsafeMutableBufferPointer { buffer, count in
                let source = unsafe buffer._extracting(last: count)
                count = 0
                return unsafe self.append(moving: source)
            }
        }
    #endif

    @_alwaysEmitIntoClient
    @discardableResult
    public mutating func append(
        moving items: inout OutputSpan<Element>
    ) -> Range<Int> {
        unsafe items.withUnsafeMutableBufferPointer { buffer, count in
            let source = unsafe buffer._extracting(first: count)
            count = 0
            return unsafe self.append(moving: source)
        }
    }
}

extension RigidDeque {
    @_alwaysEmitIntoClient
    @discardableResult
    @unsafe
    public mutating func append(
        copying items: UnsafeBufferPointer<Element>
    ) -> Range<Int> {
        precondition(
            items.count <= freeCapacity,
            "RigidDeque capacity overflow"
        )
        return unsafe _handle.uncheckedAppend(copying: items)
    }

    @_alwaysEmitIntoClient
    @discardableResult
    @unsafe
    public mutating func append(
        copying items: UnsafeMutableBufferPointer<Element>
    ) -> Range<Int> {
        unsafe self.append(copying: UnsafeBufferPointer(items))
    }

    @_alwaysEmitIntoClient
    @discardableResult
    public mutating func append(copying items: Span<Element>) -> Range<Int> {
        items.withUnsafeBufferPointer { source in
            unsafe self.append(copying: source)
        }
    }

    @_alwaysEmitIntoClient
    internal mutating func _append<
        S: Iterable & ~Copyable & ~Escapable
    >(copying items: borrowing S) throws(S.Failure)
    where S.Element == Element {
        var it = items.makeBorrowingIterator()
        while true {
            let span = try it.nextSpan()
            if span.isEmpty { break }
            self.append(copying: span)
        }
    }

    @_alwaysEmitIntoClient
    public mutating func append<S: Iterable & ~Copyable & ~Escapable>(
        copying newElements: borrowing S
    ) throws(S.Failure)
    where S.Element == Element {
        try self._append(copying: newElements)
    }

    @_alwaysEmitIntoClient
    public mutating func append(copying newElements: some Swift.Sequence<Element>) {
        let done: Void? = newElements.withContiguousStorageIfAvailable { buffer in
            unsafe self.append(copying: buffer)
            return
        }
        if done != nil { return }

        var it = _handle.uncheckedAppend(copyingPrefixOf: newElements)
        precondition(it.next() == nil, "RigidDeque capacity overflow")
    }

    @_alwaysEmitIntoClient
    public mutating func append<
        S: Iterable & Swift.Sequence<Element>
    >(
        copying items: S
    ) throws(S.Failure)
    where S.Element == Element {
        try self._append(copying: items)
    }
}
