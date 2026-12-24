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

#if !COLLECTIONS_SINGLE_MODULE
    public import InternalCollectionsUtilities
#endif

extension OrderedSet {
    @frozen
    public struct SubSequence {
        @usableFromInline
        internal var _base: OrderedSet

        @usableFromInline
        internal var _bounds: Range<Int>

        @inlinable
        @inline(__always)
        internal init(_base: OrderedSet, bounds: Range<Int>) {
            self._base = _base
            self._bounds = bounds
        }
    }
}

extension OrderedSet.SubSequence: Sendable where Element: Sendable {}

extension OrderedSet.SubSequence {
    @inlinable
    internal var _slice: Slice<_Members<Element>> {
        _base._elements[_bounds]
    }

    @inlinable
    internal func _index(of element: Element) -> Int? {
        guard let index = _base._find(element).index else { return nil }
        guard _bounds.contains(index) else { return nil }
        return index
    }
}

#if !$Embedded
    extension OrderedSet.SubSequence: CustomStringConvertible {
        public var description: String {
            _arrayDescription(for: self)
        }
    }

    extension OrderedSet.SubSequence: CustomDebugStringConvertible {
        public var debugDescription: String {
            description
        }
    }
#endif

extension OrderedSet.SubSequence: Swift.Sequence {
    public typealias Element = OrderedSet.Element
    public typealias Iterator = IndexingIterator<Self>

    @inlinable
    public func _customContainsEquatableElement(_ element: Element) -> Bool? {
        _index(of: element) != nil
    }

    @inlinable
    public __consuming func _copyToContiguousArray() -> ContiguousArray<Element> {
        _slice._copyToContiguousArray()
    }

    @inlinable
    public __consuming func _copyContents(
        initializing ptr: UnsafeMutableBufferPointer<Element>
    ) -> (Iterator, UnsafeMutableBufferPointer<Element>.Index) {
        guard !isEmpty else { return (makeIterator(), 0) }
        // The members are contiguous, so the slice always has storage to give.
        let copied: Int = _slice.withContiguousStorageIfAvailable { buffer in
            guard let p = ptr.baseAddress else {
                preconditionFailure("Attempt to copy contents into nil buffer pointer")
            }
            let c = Swift.min(buffer.count, ptr.count)
            if c > 0 {
                unsafe p.initialize(from: buffer.baseAddress!, count: c)
            }
            return c
        } ?? 0
        return (
            Iterator(_elements: self, _position: _bounds.lowerBound + copied),
            copied
        )
    }

    @inlinable
    public func withContiguousStorageIfAvailable<R>(
        _ body: (UnsafeBufferPointer<Element>) throws -> R
    ) rethrows -> R? {
        try _slice.withContiguousStorageIfAvailable(body)
    }
}

extension OrderedSet.SubSequence: _UniqueCollection {}

extension OrderedSet.SubSequence: RandomAccessCollection {
    public typealias Index = Int

    public typealias Indices = Array<Element>.SubSequence.Indices

    public typealias SubSequence = Self

    @inlinable
    @inline(__always)
    public var startIndex: Int { _bounds.lowerBound }

    @inlinable
    @inline(__always)
    public var endIndex: Int { _bounds.upperBound }

    @inlinable
    @inline(__always)
    public var indices: Indices { _slice.indices }

    @inlinable
    @inline(__always)
    public func index(after i: Int) -> Int { i + 1 }

    @inlinable
    @inline(__always)
    public func index(before i: Int) -> Int { i - 1 }

    @inlinable
    @inline(__always)
    public func formIndex(after i: inout Int) { i += 1 }

    @inlinable
    @inline(__always)
    public func formIndex(before i: inout Int) { i -= 1 }

    @inlinable
    @inline(__always)
    public func index(_ i: Int, offsetBy distance: Int) -> Int {
        i + distance
    }

    @inlinable
    @inline(__always)
    public func index(
        _ i: Int,
        offsetBy distance: Int,
        limitedBy limit: Int
    ) -> Int? {
        _slice.index(i, offsetBy: distance, limitedBy: limit)
    }

    @inlinable
    @inline(__always)
    public func distance(from start: Int, to end: Int) -> Int {
        end - start
    }

    @inlinable
    @inline(__always)
    public subscript(position: Int) -> Element {
        _slice[position]
    }

    @inlinable
    @inline(__always)
    public subscript(bounds: Range<Int>) -> SubSequence {
        _failEarlyRangeCheck(bounds, bounds: startIndex..<endIndex)
        return SubSequence(_base: _base, bounds: bounds)
    }

    @inlinable
    @inline(__always)
    public var isEmpty: Bool { _bounds.isEmpty }

    @inlinable
    @inline(__always)
    public var count: Int { _bounds.count }

    @inlinable
    @inline(__always)
    public func _customIndexOfEquatableElement(_ element: Element) -> Int?? {
        .some(_index(of: element))
    }

    @inlinable
    @inline(__always)
    public func _customLastIndexOfEquatableElement(_ element: Element) -> Int?? {
        .some(_index(of: element))
    }

    @inlinable
    @inline(__always)
    public func _failEarlyRangeCheck(_ index: Int, bounds: Range<Int>) {
        _slice._failEarlyRangeCheck(index, bounds: bounds)
    }

    @inlinable
    @inline(__always)
    public func _failEarlyRangeCheck(_ index: Int, bounds: ClosedRange<Int>) {
        _slice._failEarlyRangeCheck(index, bounds: bounds)
    }

    @inlinable
    @inline(__always)
    public func _failEarlyRangeCheck(_ range: Range<Int>, bounds: Range<Int>) {
        _slice._failEarlyRangeCheck(range, bounds: bounds)
    }
}

extension OrderedSet.SubSequence: Equatable {
    @inlinable
    public static func == (left: Self, right: Self) -> Bool {
        left._slice.elementsEqual(right._slice)
    }
}

extension OrderedSet.SubSequence: Hashable {
    @inlinable
    public func hash(into hasher: inout Hasher) {
        hasher.combine(count)
        for item in self {
            hasher.combine(item)
        }
    }
}
