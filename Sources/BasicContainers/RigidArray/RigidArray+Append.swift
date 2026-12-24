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
    public mutating func append(_ item: consuming Element) {
        precondition(!isFull, "RigidArray capacity overflow")
        _ = _buffer.append(item)
    }

    @inlinable
    public mutating func pushLast(_ item: consuming Element) -> Element? {
        _buffer.append(item)
    }
}

extension RigidArray where Element: ~Copyable {
    @_alwaysEmitIntoClient
    @discardableResult
    public mutating func append<E: Swift.Error>(
        addingCount newItemCount: Int,
        initializingWith initializer: (inout OutputSpan<Element>) throws(E) -> Void
    ) throws(E) -> Range<Int> {
        precondition(newItemCount >= 0, "Cannot add a negative number of items")
        precondition(freeCapacity >= newItemCount, "RigidArray capacity overflow")
        let start = count
        try _buffer.append(
            addingCapacity: Self._total(newItemCount),
            initializingWith: initializer
        )
        return unsafe Range(uncheckedBounds: (start, count))
    }
}

extension RigidArray where Element: ~Copyable {
    @_alwaysEmitIntoClient
    @discardableResult
    @unsafe
    public mutating func append(
        moving items: UnsafeMutableBufferPointer<Element>
    ) -> Range<Int> {
        append(addingCount: items.count) { target in
            unsafe target._append(moving: items)
        }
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
            return unsafe append(moving: source)
        }
    }

    @_alwaysEmitIntoClient
    public mutating func append(
        moving items: inout RigidArray<Element>
    ) -> Range<Int> {
        items.edit { span in
            self.append(moving: &span)
        }
    }
}

extension RigidArray {
    @_alwaysEmitIntoClient
    @discardableResult
    @unsafe
    public mutating func append(
        copying newElements: UnsafeBufferPointer<Element>
    ) -> Range<Int> {
        append(addingCount: newElements.count) { target in
            unsafe target._append(copying: newElements)
        }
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
        append(addingCount: items.count) { target in
            target._append(copying: items)
        }
    }

    @_alwaysEmitIntoClient
    @inline(__always)
    internal mutating func _append<S: Swift.Sequence<Element>>(
        prefixOf items: S
    ) -> S.Iterator {
        var rest: S.Iterator?
        append(addingCount: freeCapacity) { target in
            unsafe target.withUnsafeMutableBufferPointer { buffer, count in
                (rest, count) = unsafe items._copyContents(initializing: buffer)
            }
        }
        return unsafe rest.unsafelyUnwrapped
    }

    @inlinable
    internal mutating func _append<
        Source: Swift.Iterable & ~Copyable & ~Escapable
    >(
        copying newElements: borrowing Source
    ) throws(Source.Failure)
    where Source.Element == Element {
        try append(addingCount: freeCapacity) { target throws(Source.Failure) in
            try unsafe target.withUnsafeMutableBufferPointer { buffer, count throws(Source.Failure) in
                try unsafe newElements._copyContents(intoPrefixOf: buffer, count: &count)
            }
        }
    }

    @_alwaysEmitIntoClient
    @inline(__always)
    public mutating func append<
        Source: Swift.Iterable & ~Copyable & ~Escapable
    >(
        copying newElements: borrowing Source
    ) throws(Source.Failure)
    where Source.Element == Element {
        try _append(copying: newElements)
    }

    @_alwaysEmitIntoClient
    public mutating func append(copying newElements: some Swift.Sequence<Element>) {
        let done: Void? = newElements.withContiguousStorageIfAvailable { buffer in
            unsafe self.append(copying: buffer)
            return
        }
        if done != nil { return }

        var it = self._append(prefixOf: newElements)
        precondition(it.next() == nil, "RigidArray capacity overflow")
    }

    @_alwaysEmitIntoClient
    @inline(__always)
    public mutating func append<
        Source: Swift.Iterable & Swift.Sequence<Element>
    >(
        copying newElements: Source
    ) throws(Source.Failure)
    where Source.Element == Element {
        try _append(copying: newElements)
    }
}
