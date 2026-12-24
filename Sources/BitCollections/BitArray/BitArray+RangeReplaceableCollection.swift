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

import Bit_Vector

#if !COLLECTIONS_SINGLE_MODULE
    import InternalCollectionsUtilities
#endif

extension BitArray: RangeReplaceableCollection {}

extension BitArray {
    public mutating func reserveCapacity(_ n: Int) {
        _base.reserve(minimum: Self._length(n))
    }

    public init() {
        self.init(_base: Bit.Vector.Dynamic())
    }

    public init(repeating repeatedValue: Bool, count: Int) {
        self.init(
            _base: Bit.Vector.Dynamic(
                repeating: Bit(repeatedValue),
                count: Self._length(count)
            )
        )
    }
}

extension BitArray {
    @inlinable
    public init(_ elements: some Swift.Sequence<Bool>) {
        defer { _checkInvariants() }
        if let elements = _specialize(elements, for: BitArray.self) {
            self.init(elements)
            return
        }
        if let elements = _specialize(elements, for: BitArray.SubSequence.self) {
            self.init(elements)
            return
        }
        self.init()
        self.reserveCapacity(elements.underestimatedCount)
        self.append(contentsOf: elements)
    }

    @inlinable
    public init(_ elements: BitArray) {
        self = elements
    }

    public init(_ elements: BitArray.SubSequence) {
        self.init(_base: Self._vector(elements.base._base, elements._bounds))
    }
}

extension BitArray {
    internal static func _vector(
        of elements: some Swift.Sequence<Bool>
    ) -> Bit.Vector.Dynamic {
        if let elements = _specialize(elements, for: BitArray.self) {
            return elements._base
        }
        if let elements = _specialize(elements, for: BitArray.SubSequence.self) {
            return _vector(elements.base._base, elements._bounds)
        }
        var result = Bit.Vector.Dynamic()
        result.reserve(minimum: _length(elements.underestimatedCount))
        for element in elements {
            result.append(Bit(element))
        }
        return result
    }

    internal mutating func _replace(
        _ range: Range<Int>,
        with other: Bit.Vector.Dynamic
    ) {
        precondition(range.lowerBound >= 0 && range.upperBound <= count)
        let positions = Self._positions(range)
        Self._checked { () throws(Bit.Vector.Dynamic.Error) in
            try _base.remove(positions)
        }
        _insert(other, at: range.lowerBound)
        _checkInvariants()
    }

    public mutating func replaceSubrange(
        _ range: Range<Int>,
        with newElements: __owned some Swift.Collection<Bool>
    ) {
        _replace(range, with: Self._vector(of: newElements))
    }

    public mutating func replaceSubrange(
        _ range: Range<Int>,
        with newElements: __owned BitArray
    ) {
        _replace(range, with: newElements._base)
    }

    public mutating func replaceSubrange(
        _ range: Range<Int>,
        with newElements: __owned BitArray.SubSequence
    ) {
        _replace(range, with: Self._vector(of: newElements))
    }
}

extension BitArray {
    public mutating func append(_ newElement: Bool) {
        _base.append(Bit(newElement))
    }

    public mutating func append(
        contentsOf newElements: __owned some Swift.Sequence<Bool>
    ) {
        _insert(Self._vector(of: newElements), at: count)
    }

    public mutating func append(contentsOf newElements: BitArray) {
        _insert(newElements._base, at: count)
    }

    public mutating func append(contentsOf newElements: BitArray.SubSequence) {
        _insert(Self._vector(of: newElements), at: count)
    }
}

extension BitArray {
    public mutating func insert(_ newElement: Bool, at i: Int) {
        precondition(i >= 0 && i <= count, "Index out of bounds")
        Self._checked { () throws(Bit.Vector.Dynamic.Error) in
            try _base.insert(Bit(newElement), at: Self._position(i))
        }
    }

    public mutating func insert(
        contentsOf newElements: __owned some Swift.Collection<Bool>,
        at i: Int
    ) {
        _insert(Self._vector(of: newElements), at: i)
    }

    public mutating func insert(
        contentsOf newElements: __owned BitArray,
        at i: Int
    ) {
        _insert(newElements._base, at: i)
    }

    public mutating func insert(
        contentsOf newElements: __owned BitArray.SubSequence,
        at i: Int
    ) {
        _insert(Self._vector(of: newElements), at: i)
    }
}

extension BitArray {
    @discardableResult
    public mutating func remove(at i: Int) -> Bool {
        precondition(i >= 0 && i < count, "Index out of bounds")
        return Self._checked { () throws(Bit.Vector.Dynamic.Error) in
            try _base.remove(at: Self._position(i))
        }
    }

    public mutating func removeSubrange(_ range: Range<Int>) {
        precondition(
            range.lowerBound >= 0 && range.upperBound <= count,
            "Bounds out of range"
        )
        let positions = Self._positions(range)
        Self._checked { () throws(Bit.Vector.Dynamic.Error) in
            try _base.remove(positions)
        }
    }

    public mutating func _customRemoveLast() -> Bool? {
        precondition(!isEmpty)
        return _base.popLast()
    }

    public mutating func _customRemoveLast(_ n: Int) -> Bool {
        _removeLast(n)
        return true
    }

    @discardableResult
    public mutating func removeFirst() -> Bool {
        precondition(!isEmpty)
        return remove(at: 0)
    }

    public mutating func removeFirst(_ k: Int) {
        precondition(k >= 0 && k <= count)
        removeSubrange(0..<k)
    }

    public mutating func removeAll(keepingCapacity keepCapacity: Bool = false) {
        _base.removeAll(capacity: keepCapacity ? .kept : .released)
    }
}
