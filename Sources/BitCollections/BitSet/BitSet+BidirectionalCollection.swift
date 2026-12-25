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

import Bitset

#if !COLLECTIONS_SINGLE_MODULE
    import InternalCollectionsUtilities
#endif

extension BitSet: Swift.Sequence {
    public typealias Element = Int

    @inlinable
    @inline(__always)
    public var underestimatedCount: Int {
        return count
    }

    @inlinable
    public func makeIterator() -> Iterator {
        return Iterator(self)
    }

    @inlinable
    public func makeIterator(from index: Index) -> Iterator {
        return Iterator(_bitset: self, from: index)
    }

    public func _customContainsEquatableElement(
        _ element: Int
    ) -> Bool? {
        guard let element = UInt(exactly: element) else { return false }
        return _contains(element)
    }

    public struct Iterator: IteratorProtocol {
        internal let bitset: BitSet
        internal var position: UInt

        @usableFromInline
        internal init(_ bitset: BitSet) {
            self.bitset = bitset
            self.position = 0
        }

        @usableFromInline
        internal init(_bitset: BitSet, from start: Index) {
            precondition(start._value <= _bitset._endValue, "Invalid index")
            self.bitset = _bitset
            self.position = start._value
        }

        public mutating func next() -> Int? {
            guard let member = bitset._member(atOrAfter: position) else {
                position = bitset._endValue
                return nil
            }
            position = member &+ 1
            return Int(truncatingIfNeeded: member)
        }
    }
}

extension BitSet.Iterator: Sendable {}

extension BitSet: Swift.Collection, BidirectionalCollection {
    public var isEmpty: Bool { _base.isEmpty }

    public var count: Int { _base.count }

    public var startIndex: Index {
        Index(_value: _member(atOrAfter: 0) ?? _endValue)
    }

    public var endIndex: Index {
        Index(_value: _endValue)
    }

    public subscript(position: Index) -> Int {
        let v = Int(bitPattern: position._value)
        assert(contains(v))
        return v
    }

    public func index(after index: Index) -> Index {
        precondition(index._value < _endValue, "Invalid index")
        return Index(_value: _member(atOrAfter: index._value &+ 1) ?? _endValue)
    }

    public func index(before index: Index) -> Index {
        guard let member = _base.last(before: Self._ordinal(index._value)) else {
            preconditionFailure("Invalid index")
        }
        return Index(_value: UInt(bitPattern: Int(bitPattern: member)))
    }

    public func distance(from start: Index, to end: Index) -> Int {
        start._value <= end._value
            ? _count(in: start._value..<end._value)
            : -_count(in: end._value..<start._value)
    }

    public func index(_ index: Index, offsetBy distance: Int) -> Index {
        if let member = _base.member(
            offset: Difference(exactly: distance),
            from: Self._ordinal(index._value)
        ) {
            return Index(_value: UInt(bitPattern: Int(bitPattern: member)))
        }
        precondition(
            distance >= 0 && distance == _count(in: index._value..<_endValue),
            "Index offset out of range"
        )
        return endIndex
    }

    public func index(
        _ i: Index,
        offsetBy distance: Int,
        limitedBy limit: Index
    ) -> Index? {
        let l = self.distance(from: i, to: limit)
        if distance > 0
            ? limit >= i && l < distance
            : limit <= i && distance < l
        {
            return nil
        }
        return index(i, offsetBy: distance)
    }

    public func _customIndexOfEquatableElement(_ element: Int) -> Index?? {
        guard contains(element) else { return .some(nil) }
        return Index(_value: UInt(bitPattern: element))
    }

    public func _customLastIndexOfEquatableElement(_ element: Int) -> Index?? {
        _customIndexOfEquatableElement(element)
    }
}
