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

// The parts of RangeReplaceableCollection that OrderedSet is able to implement.

extension OrderedSet {
    @inlinable
    public mutating func removeAll(keepingCapacity keepCapacity: Bool = false) {
        _elements.removeAll(keepingCapacity: keepCapacity)
        guard keepCapacity else {
            _scale = 0
            _reservedScale = 0
            _bias = 0
            return
        }
    }

    @inlinable
    @discardableResult
    public mutating func remove(at index: Int) -> Self.Element {
        _elements._failEarlyRangeCheck(index, bounds: startIndex..<endIndex)
        return _removeExistingMember(at: index, in: _Bucket())
    }

    @inlinable
    public mutating func removeSubrange(_ bounds: Range<Int>) {
        _elements._failEarlyRangeCheck(
            bounds,
            bounds: _elements.startIndex..<_elements.endIndex
        )
        guard _scale != 0 else {
            _elements.removeSubrange(bounds)
            _checkInvariants()
            return
        }
        let c = bounds.count
        guard c > 0 else { return }
        let remainingCount = _elements.count - c
        let shrinks = remainingCount <= count / 2 || remainingCount < _minimumCapacity
        _elements.removeSubrange(bounds)
        if shrinks { _resize() }
        _checkInvariants()
    }

    @inlinable
    public mutating func removeSubrange(_ bounds: some RangeExpression<Int>) {
        removeSubrange(bounds.relative(to: self))
    }

    @inlinable
    @discardableResult
    public mutating func removeLast() -> Element {
        precondition(!isEmpty, "Cannot remove last element of an empty collection")
        guard _scale != 0 else {
            return _elements.removeLast()
        }
        guard _elements.count - 1 >= _minimumCapacity else {
            let old = _elements.removeLast()
            _resize()
            return old
        }
        defer { _checkInvariants() }
        return _elements.removeLast()
    }

    @inlinable
    public mutating func removeLast(_ n: Int) {
        precondition(n >= 0, "Cannot remove a negative number of items")
        precondition(n <= count, "Can't remove more elements than there are in the collection")
        removeSubrange(count - n..<count)
    }

    @inlinable
    @discardableResult
    public mutating func removeFirst() -> Element {
        precondition(!isEmpty, "Cannot remove first item of an empty collection")
        return remove(at: startIndex)
    }

    @inlinable
    public mutating func removeFirst(_ n: Int) {
        precondition(n >= 0, "Cannot remove a negative number of items")
        precondition(n <= count, "Cannot remove more elements than there are in the collection")
        removeSubrange(0..<n)
    }

    @inlinable
    public mutating func removeAll(
        where shouldBeRemoved: (Element) throws -> Bool
    ) rethrows {
        defer {
            _resize()
            _checkInvariants()
        }
        try _elements.removeAll(where: shouldBeRemoved)
    }
}
