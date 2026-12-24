// ===----------------------------------------------------------------------===//
//
// This source file is part of the Swift Collections open source project
//
// Copyright (c) 2022 - 2026 Apple Inc. and the Swift project authors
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
    public import InternalCollectionsUtilities
#endif

extension BitSet: _UniqueCollection {}

extension BitSet {
    public init(reservingCapacity maximumValue: Int) {
        self.init()
        self.reserveCapacity(maximumValue)
    }

    public mutating func reserveCapacity(_ maximumValue: Int) {
        _base.reserve(
            minimum: Cardinal(UInt(Swift.max(0, maximumValue)) + 1)
        )
    }
}

extension BitSet {
    public subscript(member member: Int) -> Bool {
        get {
            contains(member)
        }
        set {
            guard let member = UInt(exactly: member) else {
                precondition(!newValue, "Cannot insert a negative value to a BitSet")
                return
            }
            if newValue {
                _insert(member)
            } else {
                _remove(member)
            }
        }
    }

    public subscript(members bounds: Range<Int>) -> Slice<BitSet> {
        let bounds = bounds._clampedToUInt()
        let lower = _member(atOrAfter: bounds.lowerBound) ?? _endValue
        let upper =
            _member(
                atOrAfter: Swift.max(lower, bounds.upperBound)
            ) ?? _endValue
        return Slice(
            base: self,
            bounds: Index(_value: lower)..<Index(_value: upper)
        )
    }

    public subscript(members bounds: some RangeExpression<Int>) -> Slice<BitSet> {
        let bounds = bounds.relative(to: _AllIntegers())
        return self[members: bounds]
    }
}

internal struct _AllIntegers: Swift.Collection {
}

extension BitSet {
    @discardableResult
    public mutating func remove(at index: Index) -> Element {
        let removed = _remove(index._value)
        precondition(removed, "Invalid index")
        return Int(bitPattern: index._value)
    }

    public func filter(
        _ isIncluded: (Element) throws -> Bool
    ) rethrows -> Self {
        var result = BitSet()
        for i in self {
            guard try isIncluded(i) else { continue }
            result._insert(UInt(i))
        }
        return result
    }
}

extension _AllIntegers {
    internal var startIndex: Int { Int.min }
    internal var endIndex: Int { Int.max }

    internal subscript(position: Int) -> Int { position }

    internal func index(after i: Int) -> Int {
        i == Int.max ? Int.max : i + 1
    }
}
