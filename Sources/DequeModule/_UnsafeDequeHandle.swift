// ===----------------------------------------------------------------------===//
//
// This source file is part of the Swift Collections open source project
//
// Copyright (c) 2021 - 2026 Apple Inc. and the Swift project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
//
// See https://swift.org/LICENSE.txt for license information
//
// SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
//
// ===----------------------------------------------------------------------===//

// Changed by rule-forks from the original. The changes are in the history of this repository.

public import Buffer
public import Buffer_Ring
public import Cardinal
public import Index
public import InternalCollectionsUtilities
public import Memory
public import Memory_Small
public import Ordinal
public import Storage
public import Tagged

#if UnstableContainersPreview
    public import SpanPreview
#endif

@frozen
@usableFromInline
package struct _UnsafeDequeHandle<Element: ~Copyable>: ~Copyable {

    @usableFromInline
    package var _ring: Ring

    @inlinable
    internal init(capacity: Int, startSlot: Int = 0) {
        precondition(capacity >= 0, "The capacity cannot be negative")
        self._ring = Ring(minimumCapacity: Self._count(capacity), head: Self._index(startSlot))
    }

    @inlinable
    internal init(_ring: consuming Ring) {
        self._ring = _ring
    }
}

extension _UnsafeDequeHandle: Sendable where Element: Sendable & ~Copyable {}

extension _UnsafeDequeHandle where Element: ~Copyable {
    @inlinable
    @inline(__always)
    internal static func _index(_ offset: Int) -> Index<Element> {
        Index<Element>(_unchecked: Ordinal(UInt(bitPattern: offset)))
    }

    @inlinable
    @inline(__always)
    internal static func _count(_ count: Int) -> Index<Element>.Count {
        Index<Element>.Count(UInt(bitPattern: count))
    }

    @inlinable
    @inline(__always)
    internal static func _range(_ offsets: Range<Int>) -> Range<Index<Element>> {
        _index(offsets.lowerBound)..<_index(offsets.upperBound)
    }

    @inlinable
    internal var count: Int { Int(bitPattern: _ring.count) }

    @inlinable
    internal var capacity: Int { Int(bitPattern: _ring.capacity) }

    @inlinable
    internal var startSlot: Int { Int(bitPattern: _ring.head) }

    @inlinable
    package var _buffer: UnsafeMutableBufferPointer<Element> {
        guard capacity > 0 else { return ._empty }
        let first = unsafe _pointer(at: 0) - (count > 0 ? startSlot : 0)
        return unsafe UnsafeMutableBufferPointer(start: first, count: capacity)
    }

    @inlinable
    internal func isIdentical(to other: borrowing Self) -> Bool {
        unsafe _buffer._isIdentical(to: other._buffer)
            && count == other.count
            && startSlot == other.startSlot
    }
}

extension _UnsafeDequeHandle where Element: ~Copyable {
    @inlinable
    @_lifetime(borrow self)
    internal func span(from offset: Int) -> Span<Element> {
        _ring.span(from: Self._index(offset))
    }

    @inlinable
    @_lifetime(&self)
    internal mutating func mutableSpan(from offset: Int) -> MutableSpan<Element> {
        _ring.mutableSpan(from: Self._index(offset))
    }

    @unsafe
    @inlinable
    internal func _pointer(at offset: Int) -> UnsafeMutablePointer<Element> {
        unsafe UnsafeMutablePointer(
            mutating: span(from: offset).withUnsafeBufferPointer { unsafe $0.baseAddress.unsafelyUnwrapped }
        )
    }

    @unsafe
    @inlinable
    internal func _runs(
        forOffsets offsets: Range<Int>
    ) -> (first: UnsafeMutableBufferPointer<Element>, second: UnsafeMutableBufferPointer<Element>) {
        guard !offsets.isEmpty else { return (._empty, ._empty) }
        let split = Swift.min(span(from: offsets.lowerBound).count, offsets.count)
        let first = unsafe UnsafeMutableBufferPointer(start: _pointer(at: offsets.lowerBound), count: split)
        guard split < offsets.count else { return unsafe (first, ._empty) }
        return unsafe (
            first,
            UnsafeMutableBufferPointer(
                start: _pointer(at: offsets.lowerBound + split),
                count: offsets.count - split
            )
        )
    }

    @inlinable
    internal func spanBoundary(before offset: Int) -> (offset: Int, distance: Int) {
        let wrap = capacity - startSlot
        return offset <= wrap ? (0, offset) : (wrap, offset - wrap)
    }

    @inlinable
    internal func spanBoundary(
        before offset: Int,
        maxDistance: Int,
        limitedBy limit: Int
    ) -> (offset: Int, distance: Int) {
        let boundary = offset._clampedDown(
            towards: spanBoundary(before: offset).offset,
            maxDistance: maxDistance,
            limitedBy: limit
        )
        return (boundary, offset - boundary)
    }
}

extension _UnsafeDequeHandle {
    @inlinable
    internal func withContiguousElements<R>(
        _ body: (UnsafeBufferPointer<Element>) throws -> R
    ) rethrows -> R? {
        let run = span(from: 0)
        guard run.count == count else { return nil }
        return try run.withUnsafeBufferPointer(body)
    }

    @inlinable
    internal mutating func withContiguousMutableElements<R>(
        _ body: (inout UnsafeMutableBufferPointer<Element>) throws -> R
    ) rethrows -> R? {
        let count = self.count
        var run = mutableSpan(from: 0)
        guard run.count == count else { return nil }
        return try run.withUnsafeMutableBufferPointer { original in
            var extract = unsafe original
            defer {
                precondition(
                    unsafe extract.baseAddress == original.baseAddress && extract.count == original.count,
                    "Closure must not replace the provided buffer"
                )
            }
            return unsafe try body(&extract)
        }
    }

    @unsafe
    @inlinable
    internal func copyPrefix(into target: UnsafeMutableBufferPointer<Element>) -> Int {
        let runs = unsafe _runs(forOffsets: 0..<Swift.min(count, target.count))
        unsafe target._extracting(first: runs.first.count)
            .initializeAll(fromContentsOf: runs.first)
        unsafe target._extracting(unchecked: runs.first.count..<runs.first.count + runs.second.count)
            .initializeAll(fromContentsOf: runs.second)
        return unsafe runs.first.count + runs.second.count
    }

    @inlinable
    internal func allocateCopy() -> Self {
        var copy = Self(capacity: capacity, startSlot: startSlot)
        var offset = 0
        while offset < count {
            let run = span(from: offset)
            _ = run.withUnsafeBufferPointer { unsafe copy.uncheckedAppend(copying: $0) }
            offset += run.count
        }
        return copy
    }

    @inlinable
    internal func allocateCopy(capacity: Int) -> Self {
        precondition(capacity >= count)
        return Self(_ring: _ring.clone(capacity: Self._count(capacity)))
    }
}

extension _UnsafeDequeHandle where Element: ~Copyable {
    @inlinable
    internal mutating func reallocate(capacity newCapacity: Int) {
        let newCapacity = Swift.max(newCapacity, count)
        guard newCapacity != capacity else { return }
        _ring.reallocate(capacity: Self._count(newCapacity))
    }

    @inlinable
    internal mutating func uncheckedSwapAt(_ i: Int, _ j: Int) {
        guard i != j else { return }
        let first = unsafe _pointer(at: i)
        let second = unsafe _pointer(at: j)
        let element = unsafe first.move()
        unsafe first.moveInitialize(from: second, count: 1)
        unsafe second.initialize(to: element)
    }

    @inlinable
    internal mutating func rotate(toStartAtOffset newStart: Int) {
        _ring.rotate(to: Self._index(newStart))
    }

    @unsafe
    @inlinable
    internal mutating func closeGap(offsets: Range<Int>) {
        unsafe _ring.close(emptied: Self._range(offsets))
    }
}

extension _UnsafeDequeHandle where Element: ~Copyable {
    @inlinable
    internal mutating func uncheckedAppend(_ element: consuming Element) {
        _ = _ring.push(element, to: .back)
    }

    @inlinable
    internal mutating func uncheckedPrepend(_ element: consuming Element) {
        _ = _ring.push(element, to: .front)
    }

    @inlinable
    internal mutating func uncheckedInsert(_ element: consuming Element, at offset: Int) -> Int {
        if offset == 0 {
            _ = _ring.push(element, to: .front)
        } else {
            _ = _ring.insert(element, at: Self._index(offset))
        }
        return offset
    }

    @inlinable
    internal mutating func uncheckedAppend<E: Swift.Error>(
        addingCount newItemCount: Int,
        initializingWith body: (inout OutputSpan<Element>) throws(E) -> Void
    ) throws(E) -> Range<Int> {
        let oldCount = count
        try _ring.append(upTo: Self._count(newItemCount), initializingWith: body)
        return oldCount..<count
    }

    @inlinable
    package mutating func uncheckedPrepend<E: Swift.Error>(
        addingCount newItemCount: Int,
        initializingWith body: (inout OutputSpan<Element>) throws(E) -> Void
    ) throws(E) -> Range<Int> {
        let oldCount = count
        try _ring.prepend(upTo: Self._count(newItemCount), initializingWith: body)
        return 0..<count - oldCount
    }

    @inlinable
    package mutating func uncheckedInsert<E: Swift.Error>(
        addingCount newItemCount: Int,
        at offset: Int,
        initializingWith body: (inout OutputSpan<Element>) throws(E) -> Void
    ) throws(E) -> Range<Int> {
        try uncheckedReplaceSubrange(
            offset..<offset,
            addingCount: newItemCount,
            initializingWith: body
        )
    }

    @inlinable
    internal mutating func uncheckedReplaceSubrange<E: Swift.Error>(
        _ subrange: Range<Int>,
        addingCount newItemCount: Int,
        initializingWith body: (inout OutputSpan<Element>) throws(E) -> Void
    ) throws(E) -> Range<Int> {
        let kept = count - subrange.count
        try _ring.replace(
            range: Self._range(subrange),
            upTo: Self._count(newItemCount),
            initializingWith: body
        )
        return subrange.lowerBound..<subrange.lowerBound + count - kept
    }

    #if UnstableContainersPreview
        @inlinable
        internal mutating func uncheckedConsume(
            offsets: Range<Int>,
            with consumer: (inout InputSpan<Element>) -> Void
        ) {
            let runs = unsafe _runs(forOffsets: offsets)
            unsafe Self._consume(runs.first, with: consumer)
            unsafe Self._consume(runs.second, with: consumer)
            unsafe closeGap(offsets: offsets)
        }

        @unsafe
        @inlinable
        internal static func _consume(
            _ run: UnsafeMutableBufferPointer<Element>,
            with consumer: (inout InputSpan<Element>) -> Void
        ) {
            guard !run.isEmpty else { return }
            var span = unsafe InputSpan(buffer: run, initializedCount: run.count)
            consumer(&span)
            _ = consume span
        }
    #endif
}

extension _UnsafeDequeHandle where Element: ~Copyable {
    @unsafe
    @inlinable
    internal mutating func uncheckedAppend(
        moving items: UnsafeMutableBufferPointer<Element>
    ) -> Range<Int> {
        var remainder = unsafe items
        return uncheckedAppend(addingCount: items.count) { target in
            unsafe target._append(movingPrefixOf: &remainder)
        }
    }

    @unsafe
    @inlinable
    internal mutating func uncheckedPrepend(
        moving items: UnsafeMutableBufferPointer<Element>
    ) -> Range<Int> {
        var remainder = unsafe items
        return uncheckedPrepend(addingCount: items.count) { target in
            unsafe target._append(movingPrefixOf: &remainder)
        }
    }
}

extension _UnsafeDequeHandle {
    @unsafe
    @inlinable
    internal mutating func uncheckedAppend(
        copying items: UnsafeBufferPointer<Element>
    ) -> Range<Int> {
        var remainder = unsafe items
        return uncheckedAppend(addingCount: items.count) { target in
            unsafe target._append(copyingPrefixOf: &remainder)
        }
    }

    @unsafe
    @inlinable
    internal mutating func uncheckedPrepend(
        copying items: UnsafeBufferPointer<Element>
    ) -> Range<Int> {
        var remainder = unsafe items
        return uncheckedPrepend(addingCount: items.count) { target in
            unsafe target._append(copyingPrefixOf: &remainder)
        }
    }

    @inlinable
    internal mutating func uncheckedAppend<S: Swift.Sequence<Element>>(
        copyingPrefixOf items: S
    ) -> S.Iterator {
        var iterator = items.makeIterator()
        _ = uncheckedAppend(addingCount: capacity - count) { target in
            while !target.isFull, let item = iterator.next() {
                target.append(item)
            }
        }
        return iterator
    }

    @inlinable
    internal mutating func uncheckedPrepend<C: Swift.Collection<Element>>(
        copying items: C,
        exactCount: Int
    ) -> Range<Int> {
        var index = items.startIndex
        let range = uncheckedPrepend(addingCount: exactCount) { target in
            while !target.isFull {
                target.append(items[index])
                items.formIndex(after: &index)
            }
        }
        precondition(index == items.endIndex, "Broken Collection: count doesn't match contents")
        return range
    }
}

extension OutputSpan where Element: ~Copyable {
    @unsafe
    @inlinable
    internal mutating func _append(
        movingPrefixOf items: inout UnsafeMutableBufferPointer<Element>
    ) {
        unsafe withUnsafeMutableBufferPointer { target, count in
            unsafe target.moveInitializeAll(fromContentsOf: items._trim(first: target.count))
            count = target.count
        }
    }
}

extension OutputSpan {
    @unsafe
    @inlinable
    internal mutating func _append(copyingPrefixOf items: inout UnsafeBufferPointer<Element>) {
        unsafe withUnsafeMutableBufferPointer { target, count in
            unsafe target.initializeAll(fromContentsOf: items._trim(first: target.count))
            count = target.count
        }
    }
}

extension _UnsafeDequeHandle where Element: ~Copyable {
    @inlinable
    internal mutating func uncheckedRemove(at offset: Int) -> Element {
        _ring.remove(at: Self._index(offset))
    }

    @inlinable
    internal mutating func uncheckedRemoveFirst() -> Element { _ring.pop(from: .front) }

    @inlinable
    internal mutating func uncheckedRemoveLast() -> Element { _ring.pop(from: .back) }

    @inlinable
    internal mutating func uncheckedRemoveFirst(_ n: Int) {
        _ring.remove(range: Self._range(0..<n))
    }

    @inlinable
    internal mutating func uncheckedRemoveLast(_ n: Int) {
        _ring.remove(range: Self._range(count - n..<count))
    }

    @inlinable
    internal mutating func uncheckedRemoveAll() {
        guard count > 0 else { return }
        _ring.removeAll()
    }

    @inlinable
    internal mutating func uncheckedRemove(offsets: Range<Int>) -> Int {
        _ring.remove(range: Self._range(offsets))
        return offsets.lowerBound
    }
}

extension _UnsafeDequeHandle where Element: ~Copyable {
    @usableFromInline
    package typealias Ring = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Element>>.Ring.Bounded
}
